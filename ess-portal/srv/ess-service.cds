// ============================================================
// ESS Portal — Service Definition + UI Annotations
// File: srv/ess-service.cds
// ============================================================

using ess.db as db from '../db/schema';

// ----------------------------------------------------------
// Main OData V4 Service
// ----------------------------------------------------------
service ESSService @(path: '/ess') {

  // --- Employees (read-only via service) ---
  @readonly
  entity Employees as projection on db.Employees;

  // --- Leave Balance (read-only) ---
  @readonly
  entity LeaveBalance as projection on db.LeaveBalance;

  // --- Requests: full CRUD for employees, read for managers ---
  entity Requests as projection on db.Requests
    actions {
      // Manager approval action
      action approve(note: String(300)) returns Requests;
      // Manager rejection action
      action reject(note: String(300))  returns Requests;
      // Employee submit (Draft → Submitted)
      action submit()                   returns Requests;
    };

  // --- Audit log is read-only ---
  @readonly
  entity AuditLog as projection on db.AuditLog;
}

// ===========================================================
// UI ANNOTATIONS — Fiori Elements configuration
// ===========================================================

// --- Requests: List Report columns ---
annotate ESSService.Requests with @(
  UI.LineItem: [
    { $Type: 'UI.DataField', Value: reqId,            Label: 'Request ID'   },
    { $Type: 'UI.DataField', Value: employee.name,    Label: 'Employee'     },
    { $Type: 'UI.DataField', Value: reqType,          Label: 'Type'         },
    { $Type: 'UI.DataField', Value: title,            Label: 'Title'        },
    { $Type: 'UI.DataField', Value: amount,           Label: 'Amount (INR)' },
    { $Type: 'UI.DataField', Value: status,           Label: 'Status'       },
    { $Type: 'UI.DataField', Value: submittedAt,      Label: 'Submitted On' },
  ],
  UI.SelectionFields: [ reqType, status, employee_empId ],
  UI.HeaderInfo: {
    TypeName:       'Request',
    TypeNamePlural: 'Requests',
    Title:          { Value: title },
    Description:    { Value: reqType }
  }
);

// --- Requests: Object Page field groups ---
annotate ESSService.Requests with @(
  UI.FieldGroup #General: {
    Label: 'Request Details',
    Data: [
      { $Type: 'UI.DataField', Value: reqType },
      { $Type: 'UI.DataField', Value: title },
      { $Type: 'UI.DataField', Value: description },
      { $Type: 'UI.DataField', Value: fromDate },
      { $Type: 'UI.DataField', Value: toDate },
      { $Type: 'UI.DataField', Value: amount },
    ]
  },
  UI.FieldGroup #Status: {
    Label: 'Status & Resolution',
    Data: [
      { $Type: 'UI.DataField', Value: status },
      { $Type: 'UI.DataField', Value: submittedAt },
      { $Type: 'UI.DataField', Value: resolvedAt },
      { $Type: 'UI.DataField', Value: managerNote },
    ]
  },
  UI.Facets: [
    { $Type: 'UI.ReferenceFacet', Label: 'Request Details', Target: '@UI.FieldGroup#General' },
    { $Type: 'UI.ReferenceFacet', Label: 'Status',          Target: '@UI.FieldGroup#Status'  },
    { $Type: 'UI.ReferenceFacet', Label: 'Audit Log',       Target: 'auditLog/@UI.LineItem'  },
  ]
);

// --- AuditLog: columns shown inside the Object Page facet ---
annotate ESSService.AuditLog with @(
  UI.LineItem: [
    { $Type: 'UI.DataField', Value: changedAt,  Label: 'Timestamp'   },
    { $Type: 'UI.DataField', Value: changedBy,  Label: 'Changed By'  },
    { $Type: 'UI.DataField', Value: oldStatus,  Label: 'From Status' },
    { $Type: 'UI.DataField', Value: newStatus,  Label: 'To Status'   },
    { $Type: 'UI.DataField', Value: note,        Label: 'Note'        },
  ]
);
