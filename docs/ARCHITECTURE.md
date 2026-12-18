# GridPulse 360 – Architecture

## Data model

```mermaid
erDiagram
    USER ||--o{ FEEDER : "section officer of"
    FEEDER ||--o{ SERVICE_CONNECTION : supplies
    FEEDER ||--o{ OUTAGE_INCIDENT : "has outages"
    FIELD_CREW ||--o{ OUTAGE_INCIDENT : "assigned to"
    SERVICE_CONNECTION ||--o{ COMPLAINT : raises
    OUTAGE_INCIDENT ||--o{ COMPLAINT : groups
    FEEDER ||--o{ COMPLAINT : "copied for reporting"

    FEEDER {
        text Name "MVP-11kV-01"
        text Substation__c
        picklist Zone__c
        picklist Voltage_Level__c
        lookup Section_Officer__c
    }
    SERVICE_CONNECTION {
        text Name "consumer number"
        text Consumer_Name__c
        picklist Category__c
        checkbox Life_Support__c
        email Email__c
    }
    OUTAGE_INCIDENT {
        autonumber Name "OUT-0001"
        picklist Status__c
        picklist Severity__c
        picklist Cause__c
        datetime Outage_Start__c
        datetime ETR__c
        datetime Restored_Time__c
        number Complaint_Count__c
        formula Duration_Hours__c
    }
    COMPLAINT {
        autonumber Name "CMP-00001"
        picklist Complaint_Type__c
        picklist Channel__c
        picklist Priority__c
        picklist Status__c
        datetime SLA_Due__c
        checkbox SLA_Breached__c
        currency Compensation_Amount__c
        picklist Compensation_Status__c
    }
    FIELD_CREW {
        text Name
        picklist Zone__c
        picklist Availability__c
    }
```

`SLA_Policy__mdt` (custom metadata) holds resolution hours per priority: Critical 1, High 2, Medium 4, Low 24.

## Complaint lifecycle

```mermaid
sequenceDiagram
    autonumber
    actor C as Consumer
    participant Ch as Agent screen flow / REST API
    participant F1 as Flow 1 (before save)
    participant F2 as Flow 2 (after save)
    participant T as ComplaintTrigger + OutageIncidentService
    participant SO as Section Officer
    actor CR as Crew Supervisor

    C->>Ch: Reports no supply
    Ch->>F1: Insert Complaint__c
    F1->>F1: Copy feeder + section officer, set priority, SLA due from metadata
    F1->>F2: Record saved
    F2->>F2: Find open incident on feeder, or create one; link complaint
    F2-->>C: Acknowledgement email (complaint no., priority, target time)
    F2->>T: Complaint updated
    T->>T: Recount complaints; 25 or more = Major
    CR->>T: Assign crew (Flow 4: crew On Job), set Status = Restored + cause
    T->>T: Stamp restored time, resolve all linked complaints in bulk
    T-->>C: Flow 3: restoration email to every consumer
    Note over F2,SO: Scheduled path at SLA due: if still open, mark breached, create task and email the section officer
    SO->>SO: Approves compensation (approval process)
```

## Automation inventory

| Component | Type | Trigger | Responsibility |
| --- | --- | --- | --- |
| Complaint – Set Priority and SLA | Record-triggered flow, before save | Complaint created | Feeder, section officer, priority, SLA due |
| Complaint – Link Outage, Acknowledge and Escalate | Record-triggered flow, after save + scheduled path | Complaint created | Group into outage, acknowledgement email, SLA escalation |
| Complaint – Notify on Resolution | Record-triggered flow, after save | Status changes to Resolved | Restoration email |
| Incident – Crew Availability Sync | Record-triggered flow, after save | Incident updated | Crew On Job / Available, status Crew Assigned |
| Register Outage Complaint | Screen flow | Agent on Control Room page | Guided intake with known-outage lookup |
| ComplaintTrigger | Apex trigger | Complaint after insert/update/delete/undelete | Maintain Complaint_Count__c, Major flag |
| OutageIncidentTrigger | Apex trigger | Incident before/after update | Stamp restored time, bulk-resolve complaints |
| ComplaintRestService | Apex REST | POST /services/apexrest/v1/complaints | IVR and WhatsApp intake |
| Compensation Approval | Approval process | Submitted by agent | Section officer approves payouts |

## Design decisions

- **Flows for rules, Apex for volume.** Priority, SLA, grouping and notifications are declarative, so admins can change them. Counting and bulk resolution use Apex aggregate queries and single bulk DML, which is safe at storm volumes.
- **SLA hours in custom metadata.** Regulators set restoration standards; changing a metadata record changes every SLA without touching automation.
- **`without sharing` only in the service class.** Restoration is system automation: a crew supervisor must be able to resolve complaints owned by agents. Controllers and the REST service stay `with sharing`.
- **Permission sets instead of profiles.** Access is additive and portable; profiles stay standard.
- **Recursion guard by change detection.** The service only updates an incident when its count or severity actually changes, so restore → resolve → recount ends after one pass.

## Security model

| Object | Org-wide default | Call Centre Agent | Section Officer |
| --- | --- | --- | --- |
| Feeder | Public Read Only | Read | Read |
| Service Connection | Public Read Only | Read, Create, Edit | Read, Edit |
| Complaint | Public Read Only | Read, Create, Edit (automation fields read-only) | Read, Create, Edit, View All |
| Outage Incident | Public Read/Write | Read | Read, Create, Edit, View All |
| Field Crew | Public Read/Write | Read | Read, Edit |

Role hierarchy: Superintending Engineer → Divisional Engineer → Assistant Engineer (Section Officer) → Call Centre Agent; Crew Supervisor reports to Divisional Engineer.
