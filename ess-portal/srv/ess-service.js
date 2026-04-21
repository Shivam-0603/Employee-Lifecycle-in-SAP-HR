// ============================================================
// ESS Portal — CAP Service Event Handlers (Business Logic)
// File: srv/ess-service.js
// ============================================================

const cds = require('@sap/cds');

module.exports = cds.service.impl(async function () {

  const { Requests, LeaveBalance, AuditLog } = this.entities;

  // ----------------------------------------------------------
  // HELPER: write an audit log entry
  // ----------------------------------------------------------
  async function writeAuditLog(tx, reqId, changedBy, oldStatus, newStatus, note) {
    await tx.run(
      INSERT.into(AuditLog).entries({
        logId:     cds.utils.uuid(),
        request_reqId: reqId,
        changedBy,
        oldStatus,
        newStatus,
        note: note || '',
      })
    );
  }

  // ----------------------------------------------------------
  // VALIDATION: before CREATE a new Request
  // ----------------------------------------------------------
  this.before('CREATE', Requests, async (req) => {
    const data = req.data;

    // 1. reqType must be one of the allowed values
    const ALLOWED_TYPES = ['Leave', 'Expense', 'Travel', 'Asset'];
    if (!ALLOWED_TYPES.includes(data.reqType)) {
      req.error(400, `Invalid request type '${data.reqType}'. Allowed: ${ALLOWED_TYPES.join(', ')}.`);
      return;
    }

    // 2. Title is mandatory
    if (!data.title || data.title.trim().length === 0) {
      req.error(400, 'Title is mandatory.');
      return;
    }

    // 3. For Expense/Travel: amount must be positive
    if (['Expense', 'Travel'].includes(data.reqType)) {
      if (!data.amount || data.amount <= 0) {
        req.error(400, 'Amount must be greater than 0 for Expense and Travel requests.');
        return;
      }
    }

    // 4. For Leave: fromDate and toDate are required; fromDate <= toDate
    if (data.reqType === 'Leave') {
      if (!data.fromDate || !data.toDate) {
        req.error(400, 'From Date and To Date are mandatory for Leave requests.');
        return;
      }
      if (new Date(data.fromDate) > new Date(data.toDate)) {
        req.error(400, 'From Date cannot be after To Date.');
        return;
      }

      // 5. Check leave balance (only for Leave type)
      if (data.employee_empId) {
        const balance = await SELECT.one.from(LeaveBalance)
          .where({ empId: data.employee_empId });
        if (balance) {
          const availableAnnual = balance.annualLeave - balance.usedAnnual;
          const days = Math.ceil(
            (new Date(data.toDate) - new Date(data.fromDate)) / (1000 * 60 * 60 * 24)
          ) + 1;
          if (days > availableAnnual) {
            req.error(400,
              `Insufficient leave balance. Requested: ${days} days. Available: ${availableAnnual} days.`
            );
            return;
          }
        }
      }
    }

    // 6. New requests always start as Draft
    data.status = 'Draft';
    data.reqId  = cds.utils.uuid();
  });

  // ----------------------------------------------------------
  // ACTION: submit — Draft → Submitted
  // ----------------------------------------------------------
  this.on('submit', Requests, async (req) => {
    const { reqId } = req.params[0];

    const request = await SELECT.one.from(Requests).where({ reqId });
    if (!request) return req.error(404, `Request ${reqId} not found.`);

    if (request.status !== 'Draft') {
      return req.error(400, `Only Draft requests can be submitted. Current status: ${request.status}`);
    }

    await UPDATE(Requests)
      .set({ status: 'Submitted', submittedAt: new Date().toISOString() })
      .where({ reqId });

    await writeAuditLog(
      cds.transaction(req), reqId,
      req.user?.id || 'System',
      'Draft', 'Submitted',
      'Request submitted by employee.'
    );

    return await SELECT.one.from(Requests).where({ reqId });
  });

  // ----------------------------------------------------------
  // ACTION: approve — Submitted → Approved (Manager only)
  // ----------------------------------------------------------
  this.on('approve', Requests, async (req) => {
    const { reqId }  = req.params[0];
    const { note }   = req.data;

    const request = await SELECT.one.from(Requests).where({ reqId });
    if (!request) return req.error(404, `Request ${reqId} not found.`);

    if (request.status !== 'Submitted') {
      return req.error(400, `Only Submitted requests can be approved. Current status: ${request.status}`);
    }

    await UPDATE(Requests)
      .set({
        status:      'Approved',
        resolvedAt:  new Date().toISOString(),
        managerNote: note || 'Approved.'
      })
      .where({ reqId });

    // If Leave, deduct from balance
    if (request.reqType === 'Leave' && request.fromDate && request.toDate) {
      const days = Math.ceil(
        (new Date(request.toDate) - new Date(request.fromDate)) / (1000 * 60 * 60 * 24)
      ) + 1;
      await UPDATE(LeaveBalance)
        .set(`usedAnnual = usedAnnual + ${days}`)
        .where({ empId: request.employee_empId });
    }

    await writeAuditLog(
      cds.transaction(req), reqId,
      req.user?.id || 'Manager',
      'Submitted', 'Approved',
      note || 'Approved by manager.'
    );

    return await SELECT.one.from(Requests).where({ reqId });
  });

  // ----------------------------------------------------------
  // ACTION: reject — Submitted → Rejected (Manager only)
  // ----------------------------------------------------------
  this.on('reject', Requests, async (req) => {
    const { reqId } = req.params[0];
    const { note }  = req.data;

    if (!note || note.trim().length === 0) {
      return req.error(400, 'A rejection note is mandatory. Please provide a reason.');
    }

    const request = await SELECT.one.from(Requests).where({ reqId });
    if (!request) return req.error(404, `Request ${reqId} not found.`);

    if (request.status !== 'Submitted') {
      return req.error(400, `Only Submitted requests can be rejected. Current status: ${request.status}`);
    }

    await UPDATE(Requests)
      .set({
        status:      'Rejected',
        resolvedAt:  new Date().toISOString(),
        managerNote: note
      })
      .where({ reqId });

    await writeAuditLog(
      cds.transaction(req), reqId,
      req.user?.id || 'Manager',
      'Submitted', 'Rejected',
      note
    );

    return await SELECT.one.from(Requests).where({ reqId });
  });

  // ----------------------------------------------------------
  // GUARD: prevent editing Approved/Rejected requests
  // ----------------------------------------------------------
  this.before('UPDATE', Requests, async (req) => {
    const { reqId } = req.params[0] || {};
    if (!reqId) return;

    const request = await SELECT.one.from(Requests).where({ reqId });
    if (request && ['Approved', 'Rejected'].includes(request.status)) {
      req.error(403, `Cannot modify a request with status '${request.status}'.`);
    }
  });

  // ----------------------------------------------------------
  // GUARD: prevent deletion of non-Draft requests
  // ----------------------------------------------------------
  this.before('DELETE', Requests, async (req) => {
    const { reqId } = req.params[0] || {};
    if (!reqId) return;

    const request = await SELECT.one.from(Requests).where({ reqId });
    if (request && request.status !== 'Draft') {
      req.error(403, `Only Draft requests can be deleted.`);
    }
  });

});
