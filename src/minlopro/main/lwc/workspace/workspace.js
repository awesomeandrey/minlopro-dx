import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { EnclosingTabId, setTabLabel, setTabIcon } from 'lightning/platformWorkspaceApi';
import { log as $Log } from 'lightning/logger';
import { cloneObject, isEmpty, isNotEmpty } from 'c/utilities';
import ComponentAnalysisModal from 'c/componentAnalysisModal';

import FORM_FACTOR from '@salesforce/client/formFactor';

// Custom Permissions;
import IS_FILES_MANAGER from '@salesforce/customPermission/IsFilesManager';
import IS_LEADS_MANAGER from '@salesforce/customPermission/IsLeadManager';
import IS_OCR_USER from '@salesforce/customPermission/IsOcrUser';

export default class Workspace extends LightningElement {
    @track selectedComponentName = this.isValidComponentName(this.lc_selectedComponentName)
        ? this.lc_selectedComponentName
        : 'playground';
    @track doCollapseNav = this.lc_doCollapseNav;
    @track componentConstructor = null;
    @track error = null;

    @wire(EnclosingTabId)
    enclosingTabId = null;

    @wire(CurrentPageReference)
    wirePageReference() {
        if (isNotEmpty(this.enclosingTabId)) {
            Promise.all([
                setTabLabel(this.enclosingTabId, 'LWC Workspace'),
                setTabIcon(this.enclosingTabId, 'utility:duration_downscale', { iconAlt: 'LWC Workspace' })
            ]);
        }
    }

    get isDesktop() {
        return FORM_FACTOR === 'Large';
    }

    get unsupportedFormFactorTitle() {
        return `😕 ${this.componentConstructor?.name}`;
    }

    get unsupportedFormFactorMsg() {
        return 'Unsupported form factor detected.';
    }

    get isAnalyzeDisabled() {
        return isEmpty(this.selectedComponentName);
    }

    get components() {
        // 'name' property corresponds to LWC component API name;
        const components = [
            { label: 'Playground', name: 'playground', iconName: 'utility:activity', visible: true },
            { label: 'Currency Rollup', name: 'currencyRollupTab', iconName: 'utility:money', visible: true },
            { label: 'Duplicates Manager', name: 'duplicatesManagerTab', iconName: 'utility:groups', visible: true },
            { label: 'Datatable Contacts', name: 'datatableContactsTab', iconName: 'utility:table', visible: true },
            { label: 'Custom Combobox Demo', name: 'comboboxPlaygroundTab', iconName: 'utility:bundle_policy', visible: true },
            { label: 'LWC Modal Demo', name: 'modalDemoTab', iconName: 'utility:preview', visible: true },
            { label: 'Files Manager', name: 'filesManagerTab', iconName: 'utility:share_file', visible: IS_FILES_MANAGER },
            { label: 'Leads Conversion', name: 'leadsManagerTab', iconName: 'utility:lead', visible: IS_LEADS_MANAGER },
            {
                label: 'Approval Process Breakdown',
                name: 'approvalProcessBreakdownTab',
                iconName: 'utility:approval',
                visible: true
            },
            { label: 'Keyset Pagination', name: 'keysetPaginationTab', iconName: 'utility:breadcrumbs', visible: true },
            { label: 'Drag & Drop', name: 'dragAndDropTab', iconName: 'utility:drag', visible: true },
            { label: 'Merge PDF Files Demo', name: 'pdfLibDemoTab', iconName: 'utility:pdf_ext', visible: true },
            { label: 'TesseractJS-OCR', name: 'ocrDemoTab', iconName: 'utility:scan', visible: IS_OCR_USER },
            {
                label: 'Named Credentials Demo',
                name: 'namedCredentialsTab',
                iconName: 'utility:integration',
                visible: true
            },
            { label: 'Dynamic Formula Evaluation', name: 'dynamicFormulaTab', iconName: 'utility:formula', visible: true },
            { label: 'WYSIWYG Editor', name: 'wysiwygTab', iconName: 'utility:edit_gpt', visible: true },
            { label: 'UNABLE_TO_LOCK_ROW Demo', name: 'unableToLockRowTab', iconName: 'utility:error', visible: true },
            { label: 'Business Hours Demo', name: 'businessHoursDemoTab', iconName: 'utility:clock', visible: true },
            { label: 'Printable LWC Demo', name: 'lwcToPdfTab', iconName: 'utility:print', visible: true },
            { label: 'Workspace API Demo', name: 'workspaceApiTab', iconName: 'utility:desktop_console', visible: true },
            {
                label: 'AWS Sentiment Analysis Demo',
                name: 'awsSentimentAnalysisTab',
                iconName: 'utility:sentiment_neutral',
                visible: true
            },
            {
                label: 'Platform Events 101',
                name: 'platformEvents101Tab',
                iconName: 'utility:topic',
                visible: true
            }
        ];
        return components
            .sort(({ label: l1 }, { label: l2 }) => {
                return l1.localeCompare(l2);
            })
            .map((componentInfo) => {
                componentInfo.label = this.doCollapseNav ? '' : componentInfo.label;
                componentInfo.iconName = isEmpty(componentInfo.iconName) ? 'utility:bundle_policy' : componentInfo.iconName;
                return componentInfo;
            })
            .filter(({ visible = false }) => visible);
    }

    get selectedComponent() {
        return this.components.find(({ name }) => name === this.selectedComponentName) || {};
    }

    get lc_selectedComponentName() {
        return window.localStorage.getItem('selectedComponentName');
    }

    get lc_doCollapseNav() {
        return window.localStorage.getItem('doCollapseNav') === 'true';
    }

    async connectedCallback() {
        await this.instantiate(this.selectedComponentName);
        this.log();
    }

    async handleSelectComponent(event) {
        // Fired immediately upon 'lightning-vertical-navigation' LWC load if 'name' property is specified;
        const { name } = event.detail;
        if (this.selectedComponentName === name) {
            return;
        }
        // Capture component selection;
        this.selectedComponentName = name;
        window.localStorage.setItem('selectedComponentName', name);
        // Instantiate LWC;
        await this.instantiate(name);
        // Log to 'Lightning Logger Event' ELF
        this.log();
    }

    handleToggleNav() {
        this.doCollapseNav = !this.doCollapseNav;
        window.localStorage.setItem('doCollapseNav', `${this.doCollapseNav}`);
    }

    async instantiate(componentName) {
        this.error = null;
        try {
            // Dynamically instantiate LWC by its API name;
            const { default: componentConstructor } = await import(`c/${componentName}`);
            this.componentConstructor = componentConstructor;
        } catch (error) {
            this.error = cloneObject(error);
        }
    }

    async handleAnalyzeClick() {
        // The modal drives its own analysis call and loading state — see componentAnalysisModal.js;
        await ComponentAnalysisModal.open({
            label: `Component Analysis — ${this.selectedComponentName}`,
            size: 'medium',
            componentApiName: this.selectedComponentName
        });
    }

    isValidComponentName(componentNameToCheck) {
        return this.components.some(({ name }) => name === componentNameToCheck);
    }

    log() {
        // Log structure: Constructor Name | Event Name | Event Value
        $Log(`${this.constructor.name}.js | Selected Workspace Component Tab | ${this.selectedComponent?.label}`);
    }
}
