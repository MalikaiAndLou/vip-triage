import { LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getQueue from '@salesforce/apex/VipQueueController.getQueue';
import getQueueFor from '@salesforce/apex/VipQueueController.getQueueFor';
import getQueueOptions from '@salesforce/apex/VipQueueController.getQueueOptions';
import accept from '@salesforce/apex/VipQueueController.accept';
import escalate from '@salesforce/apex/VipQueueController.escalate';

const TIER_CLASS = {
    A1: 'tier a1', A2: 'tier a2',
    B1: 'tier b1', B2: 'tier b2', B3: 'tier b3',
    B4: 'tier b4', B5: 'tier b5', B6: 'tier b6'
};

export default class VipQueue extends NavigationMixin(LightningElement) {
    rows = [];
    queues = [];
    current = 'VIP_Concierge';
    loading = true;
    error;

    connectedCallback() {
        this.loadOptions();
        this.load();
    }

    async loadOptions() {
        try {
            const opts = await getQueueOptions();
            this.queues = opts.map((o) => ({
                label: o.label,
                value: o.value,
                className: o.value === this.current ? 'tab active' : 'tab'
            }));
        } catch (e) {
            this.queues = [];
        }
    }

    get title() {
        const q = this.queues.find((x) => x.value === this.current);
        return q ? q.label : 'Queue';
    }

    get emptyText() {
        return 'No cases waiting in ' + this.title + '.';
    }

    selectQueue(event) {
        const next = event.currentTarget.dataset.queue;
        if (next === this.current) return;
        this.current = next;
        this.queues = this.queues.map((q) => ({
            label: q.label,
            value: q.value,
            className: q.value === next ? 'tab active' : 'tab'
        }));
        this.load();
    }

    async load() {
        this.loading = true;
        this.error = undefined;
        try {
            const data = this.current === 'VIP_Concierge'
                ? await getQueue()
                : await getQueueFor({ queueName: this.current });
            this.rows = data.map((r) => ({
                ...r,
                tierClass: TIER_CLASS[r.tier] || 'tier',
                isBreakdown: r.rank === 0
            }));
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
