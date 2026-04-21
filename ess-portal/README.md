# Employee Self-Service Portal
## SAP BTP Full-Stack Cloud Application — CAP + Fiori Elements

> **Capstone Project** | SAP BTP Developer Program | KIIT

---

## Project Overview

A cloud-native Employee Self-Service Portal built entirely on **SAP Business Technology Platform (BTP)** using the **Cloud Application Programming Model (CAP)** for the OData V4 backend and **SAP Fiori Elements** for the responsive web frontend.

Employees can raise Leave, Expense, Travel, and Asset requests. Managers can approve or reject from their inbox. HR Admins have a read-only consolidated view with full audit trails.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Platform | SAP BTP — Cloud Foundry Runtime |
| Backend | SAP CAP (Node.js) |
| Data Model | CDS (Core Data Services) |
| Database | SAP HANA Cloud (SQLite for local dev) |
| Frontend | SAP Fiori Elements (List Report + Object Page) |
| Auth | SAP XSUAA (OAuth 2.0, role-based) |
| Deployment | MTA — `cf deploy` |

---

## Project Structure

```
ess-portal/
├── db/
│   ├── schema.cds          ← CDS entity definitions
│   ├── data.sql            ← Seed data reference
│   └── data/               ← CSV files for CAP auto-seeding
│       ├── ess.db-Employees.csv
│       └── ess.db-Requests.csv
├── srv/
│   ├── ess-service.cds     ← OData service + UI annotations
│   └── ess-service.js      ← Business logic + event handlers
├── app/
│   └── requests/
│       └── webapp/
│           └── manifest.json  ← Fiori Elements app descriptor
├── xs-security.json        ← XSUAA scopes and role definitions
├── mta.yaml                ← BTP deployment descriptor
├── package.json
└── README.md
```

---

## Local Development (No BTP Account Required)

### Prerequisites
- Node.js 18+
- `npm install -g @sap/cds-dk`

### Run Locally
```bash
# Clone the repository
git clone https://github.com/<your-username>/ess-portal.git
cd ess-portal

# Install dependencies
npm install

# Start the CAP server with SQLite (runs on http://localhost:4004)
npm run dev
```

The CAP server will start at `http://localhost:4004`. Open this URL to see:
- `/ess/` — OData V4 service endpoint
- `/ess/Requests` — All requests
- `/ess/Employees` — Employee master data

---

## API — Key OData Operations

| Operation | URL |
|---|---|
| List all requests | `GET /ess/Requests` |
| Get one request | `GET /ess/Requests('req-0001')` |
| Create new request | `POST /ess/Requests` |
| Submit a draft | `POST /ess/Requests('id')/submit` |
| Approve a request | `POST /ess/Requests('id')/approve` |
| Reject a request | `POST /ess/Requests('id')/reject` |

---

## Business Rules Implemented

1. Request type must be: `Leave`, `Expense`, `Travel`, or `Asset`
2. Leave requests require From/To dates with balance validation
3. Expense/Travel requests require amount > 0
4. Status flow: `Draft → Submitted → Approved / Rejected`
5. Approved/Rejected requests cannot be edited
6. Only Draft requests can be deleted
7. Rejection requires a mandatory manager note
8. Leave approval automatically deducts from employee leave balance

---

## BTP Deployment

```bash
# Build MTA archive
mbt build

# Deploy to BTP Cloud Foundry
cf login -a https://api.cf.<region>.hana.ondemand.com
cf deploy mta_archives/ess-portal_1.0.0.mtar
```

---

## Author

| Field | Value |
|---|---|
| Name | [Your Full Name] |
| Roll Number | [Your Roll Number] |
| Program | SAP BTP Developer |
| Institution | KIIT |
