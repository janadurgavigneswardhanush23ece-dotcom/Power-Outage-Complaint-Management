import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getOpenIncidents from '@salesforce/apex/OutageBoardController.getOpenIncidents';

const COLUMNS = [
    { label: 'Incident', fieldName: 'recordUrl', type: 'url',
      typeAttributes: { label: { fieldName: 'Name' }, target: '_self' } },
    { label: 'Feeder', fieldName: 'feederName' },
    { label: 'Zone', fieldName: 'zone' },
    { label: 'Status', fieldName: 'Status__c' },
    { label: 'Severity', fieldName: 'Severity__c' },
    { label: 'Complaints', fieldName: 'Complaint_Count__c', type: 'number' },
    { label: 'Hours Out', fieldName: 'Duration_Hours__c', type: 'number',
      typeAttributes: { maximumFractionDigits: 1 } },
    { label: 'ETR', fieldName: 'ETR__c', type: 'date',
      typeAttributes: { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' } }
];

export default class OutageBoard extends LightningElement {
    columns = COLUMNS;
    rows = [];
    error;
    wiredResult;

    @wire(getOpenIncidents)
    wiredIncidents(result) {
        this.wiredResult = result;
        if (result.data) {
            this.rows = result.data.map((r) => ({
                ...r,
                recordUrl: '/' + r.Id,
                feederName: r.Feeder__r ? r.Feeder__r.Name : '',
                zone: r.Feeder__r ? r.Feeder__r.Zone__c : ''
            }));
            this.error = undefined;
        } else if (result.error) {
            this.error = result.error;
            this.rows = [];
        }
    }

    get openCount() {
        return this.rows.length;
    }

    get majorCount() {
        return this.rows.filter((r) => r.Severity__c === 'Major').length;
    }

    get totalComplaints() {
        return this.rows.reduce((sum, r) => sum + (r.Complaint_Count__c || 0), 0);
    }

    get hasRows() {
        return this.rows.length > 0;
    }

    handleRefresh() {
        return refreshApex(this.wiredResult);
    }
}
