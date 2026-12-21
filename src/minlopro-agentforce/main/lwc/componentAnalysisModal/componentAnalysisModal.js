import { api, track } from 'lwc';
import LightningModal from 'lightning/modal';
import { to, cloneObject } from 'c/utilities';
import analyzeComponent from '@salesforce/apex/ComponentAnalyzerController.analyzeComponent';

export default class ComponentAnalysisModal extends LightningModal {
    // Pre-built properties;
    @api label;
    @api size;
    @api disableClose = false;

    // Custom API properties;
    @api componentApiName;

    @track loading = true;
    @track summaryHtml = null;
    @track componentNames = [];
    @track error = null;

    async connectedCallback() {
        await this.runAnalysis();
    }

    async runAnalysis() {
        this.loading = true;
        this.error = null;
        const [error, result] = await to(analyzeComponent({ componentApiName: this.componentApiName }));
        this.loading = false;
        if (error) {
            this.error = cloneObject(error);
            return;
        }
        this.summaryHtml = result.summaryHtml;
        this.componentNames = result.componentNames ?? [];
    }

    get showResult() {
        return !this.loading && !this.error;
    }

    get hasComponentNames() {
        return this.componentNames?.length > 0;
    }

    handleCloseBtn() {
        this.close();
    }
}
