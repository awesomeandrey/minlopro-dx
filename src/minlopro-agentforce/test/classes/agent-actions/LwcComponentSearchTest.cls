@IsTest
private class LwcComponentSearchTest {
    @IsTest
    static void verifySearchComponents() {
        Map<String, Object> toolingApiResponse = new Map<String, Object>{
            'records' => new List<Object>{
                new Map<String, Object>{
                    'DeveloperName' => 'workspace',
                    'NamespacePrefix' => 'c',
                    'MasterLabel' => 'Workspace',
                    'Description' => 'POC workspace component'
                },
                new Map<String, Object>{
                    'DeveloperName' => 'workspaceTile',
                    'NamespacePrefix' => 'c',
                    'MasterLabel' => 'Workspace Tile',
                    'Description' => null
                }
            }
        };

        MockedCalloutsFactory factory = MockedCalloutsFactory.getInstance();
        factory.mockDefaultRequest().withResponseBody(JSON.serialize(toolingApiResponse));
        factory.mock();

        LwcComponentSearch.Request req = new LwcComponentSearch.Request();
        req.searchTerm = 'workspace';

        Test.startTest();
        List<LwcComponentSearch.Response> responses = LwcComponentSearch.searchComponents(
            new List<LwcComponentSearch.Request>{ req }
        );
        Test.stopTest();

        Assert.areEqual(1, responses.size());
        LwcComponentSearch.Response response = responses[0];
        Assert.areEqual(2, response.components.size());
        Assert.areEqual('workspace', response.components[0].DeveloperName);
        Assert.areEqual('c', response.components[0].NamespacePrefix);
        Assert.areEqual('Workspace', response.components[0].MasterLabel);
        Assert.areEqual('workspaceTile', response.components[1].DeveloperName);
    }
}
