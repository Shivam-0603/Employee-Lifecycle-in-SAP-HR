// ============================================================
// ESS Portal — CDS Data Model
// File: db/schema.cds
// Author: [Your Name] | SAP BTP Developer
// ============================================================

namespace ess.db;

// ----------------------------------------------------------
// Employees master entity
// ----------------------------------------------------------
entity Employees {
  key empId       : String(10);
      name        : String(80)  not null;
      email       : String(100);
      department  : String(40);
      designation : String(50);
      managerId   : String(10);  // FK reference to another Employee
      joinDate    : Date;
}

// ----------------------------------------------------------
// Leave balance per employee
// ----------------------------------------------------------
entity LeaveBalance {
  key empId       : String(10);
      annualLeave : Integer default 21;
      sickLeave   : Integer default 14;
      usedAnnual  : Integer default 0;
      usedSick    : Integer default 0;
}

// ----------------------------------------------------------
// Core Requests entity — covers Leave, Expense, Travel, Asset
// ----------------------------------------------------------
entity Requests {
  key reqId         : UUID;
      employee      : Association to Employees;
      reqType       : String(20) not null;   // Leave / Expense / Travel / Asset
      title         : String(100) not null;
      description   : String(500);
      amount        : Decimal(13, 2) default 0.00;  // for Expense/Travel
      fromDate      : Date;   // Leave start / Travel from
      toDate        : Date;   // Leave end  / Travel to
      status        : String(15) default 'Draft';   // Draft / Submitted / Approved / Rejected
      submittedAt   : Timestamp;
      resolvedAt    : Timestamp;
      managerNote   : String(300);
      createdAt     : Timestamp @cds.on.insert : $now;
      modifiedAt    : Timestamp @cds.on.insert : $now  @cds.on.update : $now;
      // Composition: audit log entries belong to this request
      auditLog      : Composition of many AuditLog on auditLog.request = $self;
}

// ----------------------------------------------------------
// Immutable audit log — one record per status change
// ----------------------------------------------------------
entity AuditLog {
  key logId      : UUID;
      request    : Association to Requests;
      changedBy  : String(80);
      oldStatus  : String(15);
      newStatus  : String(15);
      note       : String(300);
      changedAt  : Timestamp @cds.on.insert : $now;
}
