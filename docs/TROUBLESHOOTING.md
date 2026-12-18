# Troubleshooting

| Symptom | Cause | Fix |
| --- | --- | --- |
| `sf` is not recognized | CLI not on PATH yet | Close and reopen the terminal or VS Code after installing Salesforce CLI |
| PowerShell: "running scripts is disabled" | Execution policy | `powershell -ExecutionPolicy Bypass -File .\scripts\deploy.ps1 gridpulse` |
| Stage 2 fails with a test error | A test assertion failed in your org | Copy the failing test name and message; re-run only stage 2 after fixing: `sf project deploy start --manifest manifest/2-code.xml --test-level RunLocalTests --target-org gridpulse` |
| Fields or tabs not visible after deploy | Fields deployed through the API are hidden until a permission set grants them | `sf org assign permset --name GridPulse_Admin --target-org gridpulse` |
| Stage 4 warning on Role | Your org's sharing settings reject the role access levels | Create the 5 roles by hand in Setup → Roles (names in docs/ARCHITECTURE.md) |
| Stage 4 warning on Dashboard | Dynamic (logged-in user) dashboards limit reached | In the dashboard's properties choose *View dashboard as: Me*, or build it by hand from the 5 reports |
| Stage 5 warning on Duplicate Rule | Matching rule still activating | Wait 2 minutes, then `sf project deploy start --manifest manifest/5-duplicate-rule.xml --target-org gridpulse` |
| Complaint saves but no priority or SLA | Flows still Draft | Setup → Flows → open each GridPulse flow → Activate |
| No emails arrive | Deliverability is "System email only", or daily email limit reached | Setup → Deliverability → All email; Developer Edition caps outbound email per day |
| SLA escalation never fires | Scheduled path waits for SLA due time | For a demo set SLA Policy *Medium* Hours to 0.05 (3 minutes), then reset to 4 |
| Control Room page missing | App page not added to the app | App Manager → GridPulse 360 → Edit → Navigation Items → add Control Room |
| create-demo-users.apex fails on licence | No Salesforce Platform licences left | Setup → Company Information → check licences; delete unused users or create fewer |
| Duplicate value error loading demo data | Data already loaded | `sf apex run --file scripts/apex/reset-demo-data.apex --target-org gridpulse`, then load again |
