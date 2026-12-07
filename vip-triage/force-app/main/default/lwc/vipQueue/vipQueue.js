import { LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getQueue from '@salesforce/apex/VipQueueController.getQueue';
import accept from '@salesforce/apex/VipQueueController.accept';
import escalate from '@salesforce/apex/VipQueueController.escalate';

const TIER_CLASS = { A1: 'tier a1', A2: 'tier a2' };

export default class VipQueue extends NavigationMixin(LightningElement) {
    rows = [];
    loading = true;
    error;

    connectedCallback() {
        this.load();
    }

    async load() {
        this.loading = true;
        this.error = undefined;
        try {
            const data = await getQueue();
            this.rows = data.map((r) => ({ ...r, tierClass: TIER_CLASS[r.tier] || 'tier' }));
        } catch (e) {
            this.error = (e && e.body && e.body.message) || 'Could not load the queue.';
        } finally {
            this.loading = false;
        }
    }

    get empty() {
        return !this.loading && this.rows.length === 0;
    }

    get count() {
        return this.rows.length;
    }

    handleAccept(event) {
        this.run(accept, event.currentTarget.dataset.id);
    }

    handleEscalate(event) {
        this.run(escalate, event.currentTarget.dataset.id);
    }

    async run(fn, id) {
        this.loading = true;
        try {
            await fn({ caseId: id });
            await this.load();
        } catch (e) {
            this.error = (e && e.body && e.body.message) || 'Action failed.';
            this.loading = false;
        }
    }

    openCase(event) {
        event.preventDefault();
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: event.currentTarget.dataset.id,
                objectApiName: 'Case',
                actionName: 'view'
            }
        });
    }
}
