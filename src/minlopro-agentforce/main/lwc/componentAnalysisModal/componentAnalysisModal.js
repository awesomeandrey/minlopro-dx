import { api, track } from 'lwc';
import LightningModal from 'lightning/modal';
import { to, waitAsync, cloneObject } from 'c/utilities';

export default class ComponentAnalysisModal extends LightningModal {
    // Pre-built properties;
    @api label;
    @api size;
    @api disableClose = false;

    // Custom API properties;
    @api componentApiName;

    @track loading = true;
    @track data = null;
    @track error = null;

    async connectedCallback() {
        await this.runAnalysis();
    }

    async runAnalysis() {
        this.loading = true;
        this.error = null;
        const [error, data] = await to(this.fetchAnalysis(this.componentApiName));
        this.loading = false;
        if (error) {
            this.error = cloneObject(error);
            return;
        }
        this.data = data;
    }

    async fetchAnalysis(componentApiName) {
        // Placeholder until ComponentAnalyzerController + Prompt Template are wired up (exercises.md);
        // no established Apex response DTO yet, so this shape is provisional;
        // Real analysis will take a few seconds (LLM round-trip) — imitate that latency here so the
        // loading UI (stencil skeleton) is exercised realistically ahead of the real integration;
        await waitAsync(4500);
        return {
            componentApiName,
            summary: `Placeholder summary for "${componentApiName}" — Apex/Prompt Template integration not wired up yet.`,
            standardComponents: ['lightning-card', 'lightning-button'],
            customComponents: ['c-error-alert'],
            parsedSuccessfully: true,
            rawResponse: null
        };
    }

    get summary() {
        return this.data?.summary;
    }

    get standardComponents() {
        return this.data?.standardComponents || [];
    }

    get customComponents() {
        return this.data?.customComponents || [];
    }

    get parsedSuccessfully() {
        return this.data?.parsedSuccessfully ?? true;
    }

    get rawResponse() {
        return this.data?.rawResponse;
    }

    get showResult() {
        return !this.loading && !this.error;
    }

    handleCloseBtn() {
        this.close();
    }
}
