import { createElement } from 'lwc';
import OutageBoard from 'c/outageBoard';
import getOpenIncidents from '@salesforce/apex/OutageBoardController.getOpenIncidents';

jest.mock(
    '@salesforce/apex/OutageBoardController.getOpenIncidents',
    () => {
        const { createApexTestWireAdapter } = require('@salesforce/sfdx-lwc-jest');
        return { default: createApexTestWireAdapter(jest.fn()) };
    },
    { virtual: true }
);

const INCIDENTS = [
    {
        Id: 'a01000000000001AAA', Name: 'OUT-0001', Status__c: 'Crew Assigned', Severity__c: 'Major',
        Complaint_Count__c: 26, Duration_Hours__c: 2.5, ETR__c: '2026-12-15T18:30:00.000Z',
        Feeder__r: { Name: 'PDR-11kV-01', Zone__c: 'West' }
    },
    {
        Id: 'a01000000000002AAA', Name: 'OUT-0002', Status__c: 'Reported', Severity__c: 'Minor',
        Complaint_Count__c: 3, Duration_Hours__c: 0.4, ETR__c: null,
        Feeder__r: { Name: 'MVP-11kV-01', Zone__c: 'East' }
    }
];

const flushPromises = () => Promise.resolve();

describe('c-outage-board', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
        jest.clearAllMocks();
    });

    function mount() {
        const element = createElement('c-outage-board', { is: OutageBoard });
        document.body.appendChild(element);
        return element;
    }

    it('shows open, major and complaint totals', async () => {
        const element = mount();
        getOpenIncidents.emit(INCIDENTS);
        await flushPromises();

        const values = [...element.shadowRoot.querySelectorAll('.slds-text-heading_medium')].map((n) => n.textContent);
        expect(values).toEqual(['2', '1', '29']);
    });

    it('flattens feeder fields and builds record links for the table', async () => {
        const element = mount();
        getOpenIncidents.emit(INCIDENTS);
        await flushPromises();

        const table = element.shadowRoot.querySelector('lightning-datatable');
        expect(table).not.toBeNull();
        expect(table.data).toHaveLength(2);
        expect(table.data[0]).toMatchObject({ feederName: 'PDR-11kV-01', zone: 'West', recordUrl: '/a01000000000001AAA' });
    });

    it('shows the empty state when there are no outages', async () => {
        const element = mount();
        getOpenIncidents.emit([]);
        await flushPromises();

        expect(element.shadowRoot.querySelector('lightning-datatable')).toBeNull();
        expect(element.shadowRoot.textContent).toContain('No open outages right now.');
    });

    it('shows an error message when the Apex call fails', async () => {
        const element = mount();
        getOpenIncidents.error();
        await flushPromises();

        expect(element.shadowRoot.querySelector('.slds-text-color_error')).not.toBeNull();
    });
});
