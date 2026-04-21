-- ============================================================
-- ESS Portal — Seed / Sample Data
-- File: db/data.sql
-- Run automatically by CAP when using SQLite in dev mode
-- ============================================================

-- Employees
INSERT INTO ess_db_Employees VALUES ('E001','Arjun Mehta','arjun.mehta@company.com','Engineering','Software Engineer','M001','2022-06-01');
INSERT INTO ess_db_Employees VALUES ('E002','Priya Sharma','priya.sharma@company.com','HR','HR Specialist','M002','2021-03-15');
INSERT INTO ess_db_Employees VALUES ('E003','Rohan Verma','rohan.verma@company.com','Finance','Finance Analyst','M002','2023-01-10');
INSERT INTO ess_db_Employees VALUES ('M001','Deepa Nair','deepa.nair@company.com','Engineering','Engineering Manager',NULL,'2019-07-01');
INSERT INTO ess_db_Employees VALUES ('M002','Suresh Pillai','suresh.pillai@company.com','HR','HR Manager',NULL,'2018-04-01');

-- Leave Balances
INSERT INTO ess_db_LeaveBalance VALUES ('E001',21,14,5,2);
INSERT INTO ess_db_LeaveBalance VALUES ('E002',21,14,8,0);
INSERT INTO ess_db_LeaveBalance VALUES ('E003',21,14,3,1);
INSERT INTO ess_db_LeaveBalance VALUES ('M001',21,14,10,3);
INSERT INTO ess_db_LeaveBalance VALUES ('M002',21,14,6,1);
