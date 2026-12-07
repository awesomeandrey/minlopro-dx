// Picklist values separator character for multi-select combobox;
export const MULTI_PICKLIST_SEPARATOR = ';';

// Distance (in px) from the viewport bottom at which an open dropdown flips to render above its input instead of below;
export const DROPDOWN_FLIP_THRESHOLD_PX = 230;

// Gap (relative to input height) kept between a flipped-up dropdown and its input - tuned empirically;
const UPWARD_FLIP_GAP_MULTIPLIER = 1.2;

// How often (in ms) 'fixed' mode polls the input's position while its dropdown is open;
const POSITION_CHECK_INTERVAL_MS = 20;

export const isElementCloseToViewportBottom = (element, threshold = 100) => {
    const rect = element.getBoundingClientRect();
    const viewportHeight = window.innerHeight;
    const bottomPosition = rect.bottom;
    // Distance from the bottom of the element to the bottom of the viewport
    const distanceFromBottom = viewportHeight - bottomPosition;
    // Check if the distance is less than the threshold
    return distanceFromBottom <= threshold;
};

// Combobox Fixed Mode Monitor;
export class FixedDropdownMonitor {
    constructor({ selectInputElement, selectDropdownElement, hideDropdown, isModalContext = false, log }) {
        this.selectInputElement = selectInputElement;
        this.selectDropdownElement = selectDropdownElement;
        this.hideDropdown = hideDropdown;
        this.isModalContext = isModalContext;
        // 'log' must already be bound to the combobox instance by the caller - it reads the
        // combobox's own 'debugModeEnabled'/'constructor.name', not this monitor's;
        this.log = log;
        this.originalInputRect = null;
        this.checkIntervalId = null;
    }

    get $input() {
        return this.selectInputElement();
    }

    get $dropdown() {
        return this.selectDropdownElement();
    }

    applyAndObserve() {
        // Already observing;
        if (this.checkIntervalId !== null) return;
        this.log(this.applyAndObserve);

        this.originalInputRect = this.$input.getBoundingClientRect();

        // Catches the input moving due to a window-level resize/scroll immediately;
        window.addEventListener('resize', this.hideDropdown, { once: true, capture: false });
        window.addEventListener('scroll', this.hideDropdown, { once: true, capture: false });

        this.positionDropdown(this.originalInputRect);

        /**
         * A poll is also needed to catch the input moving because an ANCESTOR scrollable
         * container (e.g. a modal body) scrolled: 'scroll' events don't bubble AND aren't
         * composed, so they never cross a shadow boundary - meaning no 'window' listener
         * (capturing or not) can observe one fired on an element inside a shadow root, which
         * is true for virtually every scrollable ancestor an LWC combobox can have;
         */
        this.checkIntervalId = setInterval(() => this.closeIfInputMoved(), POSITION_CHECK_INTERVAL_MS);
    }

    closeIfInputMoved() {
        const inputRect = this.$input?.getBoundingClientRect();
        if (inputRect && (inputRect.top !== this.originalInputRect.top || inputRect.left !== this.originalInputRect.left)) {
            this.hideDropdown();
        }
    }

    positionDropdown(inputRect) {
        const dropdownElement = this.$dropdown;
        const rect = dropdownElement.getBoundingClientRect();
        dropdownElement.style.position = 'fixed';
        dropdownElement.style.width = `${rect.width}px`;
        dropdownElement.style.zIndex = '999999';
        dropdownElement.style.top = this.calculateTop(rect, inputRect);
        /**
         * Correlate depending on modal context (in modal context
         * there is no need to change 'left' and 'transform' style props);
         */
        if (!this.isModalContext) {
            dropdownElement.style.left = `${rect.left}px`;
            dropdownElement.style.transform = 'none';
        }
    }

    calculateTop(dropdownRect, inputRect) {
        if (!isElementCloseToViewportBottom(this.$input, DROPDOWN_FLIP_THRESHOLD_PX)) {
            return `${dropdownRect.top}px`;
        }
        // Not enough room below the input - flip the dropdown to render above it instead;
        const flippedTop = dropdownRect.top - dropdownRect.height - inputRect.height * UPWARD_FLIP_GAP_MULTIPLIER;
        return `${flippedTop}px`;
    }

    unobserve() {
        this.log(this.unobserve);
        clearInterval(this.checkIntervalId);
        this.checkIntervalId = null;
        window.removeEventListener('resize', this.hideDropdown, { capture: false });
        window.removeEventListener('scroll', this.hideDropdown, { capture: false });
    }
}
