# Demo video script (about 9 minutes)

**Before recording**
- Deploy, activate flows, load demo data, create demo users (see README).
- Setup → Custom Metadata Types → SLA Policy → set *Medium* Hours to `0.05` so a breach happens during the recording. Reset to `4` afterwards.
- Enable *Administrators Can Log in as Any User* (Setup → Login Access Policies) so you can switch to Ravi, Lakshmi and Kiran.
- Record at 1080p with OBS Studio or Loom. Close unrelated tabs.

| Time | Show on screen | Say |
| --- | --- | --- |
| 0:00–0:45 | Problem Statement PDF | "I'm J.D.V. Dhanush from ANITS ECE. GridPulse 360 helps a power distribution company handle outage complaints. When a feeder trips, hundreds of consumers call separately, critical consumers wait in the same queue, and nobody tracks restoration time." |
| 0:45–1:45 | Setup → Schema Builder; Feeder and Service Connection records | Five objects. Every consumer belongs to a feeder, so the system knows who is affected by each fault. |
| 1:45–3:15 | Login as Ravi Agent → Control Room → Register Outage Complaint for consumer `1121300000` | Show complaint number, Medium priority, SLA time. Open the record: feeder, section officer and a new outage incident filled automatically. Show the acknowledgement email. |
| 3:15–4:00 | Log a second complaint on the same feeder, then a *Line Snapped / Sparking* one | Second joins the same incident (count 2). Safety complaint becomes Critical with a 1-hour SLA. |
| 4:00–4:45 | Terminal: `sf apex run --file scripts/apex/simulate-storm.apex` → Live Outage Board | "A storm trips feeder PDR-11kV-01." 26 complaints, one incident, automatically Major. |
| 4:45–5:30 | Workbench REST Explorer, POST for consumer `1121300003` | "Consumers can also report through WhatsApp or IVR." 201 response, priority High because it is a hospital. |
| 5:30–6:30 | Login as Kiran → storm incident → assign Crew Delta (error: off duty) → assign Crew Alpha → Restored without cause (error) → add Tree Fall | All 26 complaints resolve at once, crew becomes Available again, consumers receive restoration emails. |
| 6:30–7:15 | Breached complaint (from 1:45) → escalation task → enter compensation → Submit for Approval → login as Lakshmi → Approve | SLA breach escalates automatically; compensation is controlled by approval. |
| 7:15–8:15 | Outage Control Room dashboard | Restoration time by cause, breach rate, channels, weakest feeders: "Management can now target maintenance." |
| 8:15–9:00 | Permission sets, Apex test results, Jest results, GitHub repository | Security model, 12 passing Apex tests, 4 Jest tests, CI. Close with impact: fewer repeat calls, faster restoration, provable SLA compliance. |
