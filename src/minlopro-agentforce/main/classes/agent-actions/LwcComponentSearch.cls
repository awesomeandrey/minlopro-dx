@SuppressWarnings('PMD')
public inherited sharing class LwcComponentSearch {
    public class Request {
        @InvocableVariable(label='Search Keyword' required=true)
        public String searchTerm;
    }

    public class Response {
        @InvocableVariable(label='Matching Components')
        public List<ToolingApi.LightningComponentBundle> components;
    }

    @InvocableMethod(
        label='Search LWC Components'
        description='Searches Lightning Web Component bundles across the org by keyword (matched against developer name and label) and returns up to 5 best matches, via the Tooling API.'
    )
    public static List<Response> searchComponents(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            responses.add(searchFor(req.searchTerm));
        }
        return responses;
    }

    private static Response searchFor(String searchTerm) {
        String escapedTerm = String.escapeSingleQuotes(searchTerm);
        String soql =
            'SELECT Id, DeveloperName, NamespacePrefix, MasterLabel, Description \n' +
            'FROM LightningComponentBundle \n' +
            'WHERE DeveloperName LIKE \'%' +
            escapedTerm +
            '%\' \n' +
            'OR MasterLabel LIKE \'%' +
            escapedTerm +
            '%\' \n' +
            'LIMIT 5';

        Response response = new Response();
        response.components = (List<ToolingApi.LightningComponentBundle>) ToolingApi.query(
            soql,
            List<ToolingApi.LightningComponentBundle>.class
        );
        return response;
    }
}
