# Power Outage Complaint Management (GridPulse 360)

[![CI](https://github.com/janadurgavigneswardhanush23ece-dotcom/Power-Outage-Complaint-Management/actions/workflows/ci.yml/badge.svg)](https://github.com/janadurgavigneswardhanush23ece-dotcom/Power-Outage-Complaint-Management/actions/workflows/ci.yml)
![Salesforce API](https://img.shields.io/badge/Salesforce%20API-62.0-00A1E0)
![License](https://img.shields.io/badge/license-MIT-green)

A Salesforce CRM that helps a power distribution company (Solara Energy Utilities) turn hundreds of scattered outage complaints into one managed outage incident: prioritised, dispatched, tracked against service-level timelines and closed with an automatic message to every affected consumer.

**Author:** J.D.V. Dhanush (Roll No. A23126512157), B.Tech ECE, Section C, Anil Neerukonda Institute of Technology & Sciences (ANITS), Visakhapatnam

**Client (project list):** Solara Energy Utilities, Energy & Utilities

---

## The business problem

When an 11 kV feeder trips in a storm, every consumer on it calls the call centre, WhatsApp line or section office. Each call is logged separately, so:

- one fault produces hundreds of unconnected complaints and duplicate crew visits;
- hospitals and life-support consumers wait in the same queue as everyone else;
- a live-wire hazard sits in the same list as a voltage complaint;
- nobody can prove restoration happened within regulatory time limits;
- consumers get no complaint number or update, so they call again.

Full statement: [docs/Problem_Statement.pdf](docs/Problem_Statement.pdf)

## The solution

| Capability | How it works |
| --- | --- |
| Multichannel intake | Agent screen flow on the Control Room page; Apex REST endpoint for IVR / WhatsApp |
| Automatic triage | Safety hazard → Critical, critical-care / life-support → High, voltage fluctuation → Low, others → Medium |
| SLA tracking | Due time from `SLA_Policy__mdt`; scheduled path escalates breaches to the section officer |
| Outage grouping | Complaints on the same feeder join one Outage Incident; 25+ complaints → Major |
| Crew dispatch | Off-duty crews blocked; crew availability follows the incident |
| One-click restoration | Restoring an incident resolves every linked complaint and emails each consumer |
| Compensation | Approval process routes payouts for breached complaints to the section officer |
| Control room | Live Outage Board (LWC) and Outage Control Room dashboard with 5 reports |

Architecture, diagrams and design decisions: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)

## What is in the repository

| Area | Components |
| --- | --- |
| Data model | 5 custom objects, 39 fields, 8 list views, 5 page layouts, 6 tabs, Lightning app |
| Data quality | 6 validation rules, matching rule + duplicate rule on consumer number |
| Configuration | `SLA_Policy__mdt` with 4 records, Path on both Status fields |
| Automation | 5 flows, Compensation Approval process with 4 field updates |
| Apex | `OutageIncidentService`, `ComplaintTrigger`, `OutageIncidentTrigger`, `OutageBoardController`, `ComplaintRestService` |
| UI | `outageBoard` LWC, Control Room app page |
| Security | 3 permission sets, 5 roles, org-wide defaults per object |
| Analytics | 5 reports, Outage Control Room dashboard |
| Tests | `GridPulseTests` (7), `GridPulseFlowTests` (5), Jest `outageBoard.test.js` (4) |
| Scripts | Staged deploy (bash + PowerShell), demo data, demo users, storm simulation, reset |
| CI | GitHub Actions: Jest on every push; Apex validation when an org secret is set |

```
├── force-app/main/default/   Salesforce source (objects, flows, classes, lwc, …)
├── manifest/                 package.xml + one manifest per deployment stage
├── scripts/                  deploy.sh, deploy.ps1, apex/*.apex
├── data/                     sample CSVs (feeders, crews, consumers)
├── docs/                     problem statement, implementation guide, architecture, demo script
├── config/                   scratch org definition
└── .github/workflows/ci.yml
```

## Quick start

**You need:** a free [Developer Edition org](https://developer.salesforce.com/signup), [Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli), Node.js 20 (only for Jest tests).

```bash
# 1. Connect your org
sf org login web --alias gridpulse

# 2. Deploy (5 stages; stage 2 runs the Apex tests)
./scripts/deploy.sh gridpulse                                         # macOS / Linux / Git Bash
powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 gridpulse   # Windows
```

3. **Setup → Flows**: activate the 5 GridPulse flows (they deploy as Draft).
4. Edit `demoEmail` in `scripts/apex/load-demo-data.apex` and `scripts/apex/create-demo-users.apex`, then:

```bash
sf apex run --file scripts/apex/load-demo-data.apex         --target-org gridpulse
sf apex run --file scripts/apex/create-demo-users.apex      --target-org gridpulse
sf apex run --file scripts/apex/assign-section-officer.apex --target-org gridpulse
sf apex run test --class-names GridPulseTests --class-names GridPulseFlowTests \
  --result-format human --code-coverage --target-org gridpulse
sf org open --target-org gridpulse
```

5. App Launcher → **GridPulse 360** → **Control Room**.

Before org setup, set **Company Information → Time Zone** to IST and **Deliverability → All email**.

### Deployment stages

| Stage | Manifest | Contents | Required |
| --- | --- | --- | --- |
| 1 | `1-data-model.xml` | Objects, fields, validation rules, list views, layouts, tabs, SLA metadata | Yes |
| 2 | `2-code.xml` | Apex, triggers, LWC (runs local tests) | Yes |
| 3 | `3-automation-and-ui.xml` | Flows, approval process, Control Room page, Path, app, permission sets | Yes |
| 4 | `4-org-setup-and-analytics.xml` | Roles, matching rule, reports, dashboard | Optional |
| 5 | `5-duplicate-rule.xml` | Duplicate rule (needs the matching rule active) | Optional |

If a stage fails, see [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md).

## Demo

```bash
sf apex run --file scripts/apex/simulate-storm.apex --target-org gridpulse
```

Creates 26 complaints on feeder PDR-11kV-01, including a live-wire hazard → one Major outage on the Live Outage Board. Full 9-minute walkthrough: [docs/DEMO_SCRIPT.md](docs/DEMO_SCRIPT.md)

### REST API

`POST /services/apexrest/v1/complaints`

```json
{ "consumerNumber": "1121300003", "complaintType": "No Supply", "channel": "WhatsApp", "description": "No power since 7 pm" }
```

| Status | Meaning |
| --- | --- |
| 201 | Created; returns `complaintNumber`, `priority`, `slaDue`, `outageIncident`, `etr` |
| 400 | Missing `consumerNumber` or `complaintType` |
| 404 | Unknown consumer number |

## Testing

```bash
npm ci && npm run test:unit            # LWC Jest tests
sf apex run test --class-names GridPulseTests --class-names GridPulseFlowTests --code-coverage --result-format human --target-org gridpulse
```

`GridPulseFlowTests` checks that each flow is active before asserting its behaviour, so it passes during deployment and proves the flows once they are activated.

## Documentation

| Document | Contents |
| --- | --- |
| [Problem Statement](docs/Problem_Statement.pdf) ([docx](docs/Problem_Statement.docx)) | Overview, problem, objectives, stakeholders, 9 epics and 19 user stories |
| [Implementation Documentation](docs/Power_Outage_Complaint_Management_Implementation_Documentation.docx) | Complete build and test report with screenshots from the working org |
| [Implementation Guide](docs/Implementation_Guide.pdf) ([docx](docs/Implementation_Guide.docx)) | Phase-by-phase build with configuration, code and screenshot checklist |
| [Architecture](docs/ARCHITECTURE.md) | Data model, lifecycle sequence, automation inventory, design decisions, security |
| [Demo Script](docs/DEMO_SCRIPT.md) | 9-minute video walkthrough |
| [Troubleshooting](docs/TROUBLESHOOTING.md) | Common deployment and demo issues |

## Known limitation

If many complaints for a feeder with no open outage arrive in a single bulk insert, each can open its own incident, because Flow 2 looks for an open incident per record before any is created. Agent, API and one-by-one intake are unaffected, and `simulate-storm.apex` inserts the first complaint separately. A production version would move grouping into the Apex trigger.

## License

[MIT](LICENSE)
