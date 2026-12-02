import { LightningElement, api } from 'lwc';

/**
 * @description Flow Screen wrapper around DigEx reCAPTCHA Form.
 * Blocks screen navigation until the reCAPTCHA challenge is verified.
 */
export default class DigExReCaptchaFlowScreen extends LightningElement {
    get isReCaptchaValid() {
        return this.refs.reCaptchaForm?.isValid ?? false;
    }

    @api
    validate() {
        if (!this.isReCaptchaValid) {
            return {
                isValid: false,
                errorMessage: 'Please complete the reCAPTCHA verification before continuing.'
            };
        }
        return { isValid: true };
    }
}
