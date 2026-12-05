import Combobox from 'c/combobox';
import { createElement } from 'lwc';

// Mock Custom Labels (virtual, since they're not real files on disk for Jest);
jest.mock('@salesforce/label/c.Commons_Lbl_SelectOption', () => ({ default: 'Select an option' }), { virtual: true });
jest.mock('@salesforce/label/c.Commons_Lbl_SelectMultipleOptions', () => ({ default: 'Select multiple options' }), {
    virtual: true
});
jest.mock('@salesforce/label/c.Commons_Lbl_NItems', () => ({ default: '{0} items selected' }), { virtual: true });
jest.mock('@salesforce/label/c.Commons_Lbl_CompleteThisField', () => ({ default: 'Complete this field.' }), { virtual: true });
jest.mock('@salesforce/label/c.Commons_Lbl_NoMatchesFound', () => ({ default: 'No matches found' }), { virtual: true });

const OPTIONS = [
    { label: 'Apple', value: 'apple' },
    { label: 'Banana', value: 'banana' },
    { label: 'Cherry', value: 'cherry' }
];

function createCombobox(props = {}) {
    const element = createElement('c-combobox', { is: Combobox });
    Object.assign(element, { options: OPTIONS, ...props });
    document.body.appendChild(element);
    return element;
}

function flushPromises() {
    // Combobox's outside-click listener is (re)attached inside a setTimeout (see c/utilities' `wait()`),
    // so a macrotask flush is needed in addition to the microtask queue;
    return new Promise((resolve) => {
        setTimeout(resolve, 0);
    });
}

describe('c-combobox searchable mode', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
        jest.clearAllMocks();
    });

    it('keeps the input readonly and click-toggle behavior by default (backward compatibility)', async () => {
        const element = createCombobox();
        await flushPromises();

        const input = element.shadowRoot.querySelector('input.slds-combobox__input');
        expect(input.hasAttribute('readonly')).toBe(true);

        input.click();
        await flushPromises();
        expect(element.shadowRoot.querySelector('div[role="listbox"]')).not.toBeNull();

        input.click();
        await flushPromises();
        expect(element.shadowRoot.querySelector('div[role="listbox"]')).toBeNull();
    });

    it('removes the readonly attribute when searchable is enabled', async () => {
        const element = createCombobox({ searchable: true });
        await flushPromises();

        const input = element.shadowRoot.querySelector('input.slds-combobox__input');
        expect(input.hasAttribute('readonly')).toBe(false);
    });

    it('filters rendered options by case-insensitive label substring while typing', async () => {
        const element = createCombobox({ searchable: true });
        await flushPromises();

        const input = element.shadowRoot.querySelector('input.slds-combobox__input');
        input.value = 'an';
        input.dispatchEvent(new CustomEvent('input'));
        await flushPromises();

        const items = element.shadowRoot.querySelectorAll('li.slds-listbox__item');
        const labels = Array.from(items).map((item) => item.querySelector('.slds-truncate').textContent.trim());
        expect(labels).toEqual(['Banana']);
    });

    it('shows a "no results" row without disabling the component when nothing matches', async () => {
        const element = createCombobox({ searchable: true });
        await flushPromises();

        const input = element.shadowRoot.querySelector('input.slds-combobox__input');
        input.value = 'zzz-no-match';
        input.dispatchEvent(new CustomEvent('input'));
        await flushPromises();

        expect(element.shadowRoot.querySelector('.slds-listbox__item_no-results')).not.toBeNull();
        // Component must remain the interactive (non-disabled) template, not fall back to the read-only template;
        expect(element.shadowRoot.querySelector('div[role="listbox"]')).not.toBeNull();
        expect(element.shadowRoot.querySelector('input.slds-combobox__input')).not.toBeNull();
    });

    it('reverts the input display to the selected labels (not leftover search text) once closed, in multi-select mode', async () => {
        const element = createCombobox({ searchable: true, multiSelect: true });
        await flushPromises();

        const input = element.shadowRoot.querySelector('input.slds-combobox__input');
        input.click();
        input.value = 'App';
        input.dispatchEvent(new CustomEvent('input'));
        await flushPromises();

        element.shadowRoot.querySelector('li[data-value="apple"]').click();
        await flushPromises();

        // Close the dropdown by dispatching the global click-outside listener;
        window.dispatchEvent(new CustomEvent('click'));
        await flushPromises();

        expect(element.shadowRoot.querySelector('div[role="listbox"]')).toBeNull();
        expect(input.value).toBe('Apple');
    });

    it('closes the dropdown and clears the search term on Escape', async () => {
        const element = createCombobox({ searchable: true });
        await flushPromises();

        const input = element.shadowRoot.querySelector('input.slds-combobox__input');
        input.click();
        input.value = 'Ban';
        input.dispatchEvent(new CustomEvent('input'));
        await flushPromises();
        expect(input.value).toBe('Ban');

        input.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true }));
        await flushPromises();

        expect(element.shadowRoot.querySelector('div[role="listbox"]')).toBeNull();
        expect(input.value).toBe('');
    });

    it('does not toggle-close an already-open searchable dropdown when the input is clicked again', async () => {
        const element = createCombobox({ searchable: true });
        await flushPromises();

        const input = element.shadowRoot.querySelector('input.slds-combobox__input');
        input.click();
        await flushPromises();
        expect(element.shadowRoot.querySelector('div[role="listbox"]')).not.toBeNull();

        input.click();
        await flushPromises();
        expect(element.shadowRoot.querySelector('div[role="listbox"]')).not.toBeNull();
    });
});
