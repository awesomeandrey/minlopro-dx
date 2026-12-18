public without sharing class ComponentAnalyzerController {
    private static final String PROMPT_TEMPLATE_NAME = 'LWC_Technical_Overview';

    @AuraEnabled
    public static String analyzeComponent(String componentApiName) {
        try {
            ConnectApi.EinsteinPromptTemplateGenerationsInput genAiInput = new ConnectApi.EinsteinPromptTemplateGenerationsInput();
            genAiInput.isPreview = false;
            genAiInput.additionalConfig = new ConnectApi.EinsteinLlmAdditionalConfigInput();
            genAiInput.additionalConfig.applicationName = 'PromptBuilderPreview';

            ConnectApi.WrappedValue wrappedComponentApiName = new ConnectApi.WrappedValue();
            wrappedComponentApiName.value = componentApiName;

            Map<String, ConnectApi.WrappedValue> inputParams = new Map<String, ConnectApi.WrappedValue>();
            inputParams.put('Input:componentApiName', wrappedComponentApiName);
            genAiInput.inputParams = inputParams;

            ConnectApi.EinsteinPromptTemplateGenerationsRepresentation generationsOutput = ConnectApi.EinsteinLLM.generateMessagesForPromptTemplate(
                PROMPT_TEMPLATE_NAME,
                genAiInput
            );

            if (generationsOutput?.generations == null || generationsOutput.generations.isEmpty()) {
                throw new CalloutException('Prompt template returned no generations.');
            }

            return generationsOutput.generations[0].text;
        } catch (Exception rootException) {
            Logger.error(rootException);
            AuraHandledException auraEx = new AuraHandledException(rootException.getMessage());
            auraEx.initCause(rootException);
            throw auraEx;
        }
    }
}
