@SuppressWarnings('PMD')
public inherited sharing class LwcComponentSourceAction {
    public class Request {
        @InvocableVariable(label='Component API Name' required=true)
        public String componentApiName;
    }

    public class Response {
        @InvocableVariable(label='HTML Markup')
        public String html;
        @InvocableVariable(label='JS Controller')
        public String js;
        @InvocableVariable(label='Meta XML')
        public String metaXml;
    }

    @InvocableMethod(
        label='Get LWC Component Source'
        description='Retrieves the HTML, JS controller, and meta.xml source for a Lightning Web Component by its API name, via the Tooling API.'
    )
    public static List<Response> getComponentSource(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            responses.add(getSourceFor(req.componentApiName));
        }
        return responses;
    }

    private static Response getSourceFor(String componentApiName) {
        String soql =
            'SELECT Id, FilePath, Format, Source, LightningComponentBundle.DeveloperName \n' +
            'FROM LightningComponentResource \n' +
            'WHERE LightningComponentBundle.DeveloperName = \'' +
            String.escapeSingleQuotes(componentApiName) +
            '\'';
        List<ToolingApi.LightningComponentResource> resources = (List<ToolingApi.LightningComponentResource>) ToolingApi.query(
            soql,
            List<ToolingApi.LightningComponentResource>.class
        );

        Response response = new Response();
        for (ToolingApi.LightningComponentResource resource : resources) {
            if (resource.FilePath.endsWith('.js-meta.xml')) {
                response.metaXml = resource.Source;
            } else if (resource.FilePath.endsWith('.html')) {
                response.html = resource.Source;
            } else if (resource.FilePath.endsWith('.js')) {
                response.js = resource.Source;
            }
        }
        return response;
    }
}
