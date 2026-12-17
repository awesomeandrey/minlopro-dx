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
    @track summary = null;
    @track error = null;

    async connectedCallback() {
        await this.runAnalysis();
    }

    async runAnalysis() {
        this.loading = true;
        this.error = null;
        const [error, summary] = await to(analyzeComponent({ componentApiName: this.componentApiName }));
        this.loading = false;
        if (error) {
            this.error = cloneObject(error);
            return;
        }
        this.summary = summary;
    }

    get showResult() {
        return !this.loading && !this.error;
    }

    handleCloseBtn() {
        this.close();
    }
}
