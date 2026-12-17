@IsTest
private class LwcComponentSourceActionTest {
    @IsTest
    static void verifyGetComponentSource() {
        String componentApiName = 'sampleComponent';
        String html = '<template><div>Hello</div></template>';
        String js = 'import { LightningElement } from "lwc";\nexport default class SampleComponent extends LightningElement {}';
        String metaXml = '<?xml version="1.0" encoding="UTF-8"?><LightningComponentBundle></LightningComponentBundle>';

        Map<String, Object> toolingApiResponse = new Map<String, Object>{
            'records' => new List<Object>{
                new Map<String, Object>{ 'FilePath' => componentApiName + '.html', 'Source' => html },
                new Map<String, Object>{ 'FilePath' => componentApiName + '.js', 'Source' => js },
                new Map<String, Object>{ 'FilePath' => componentApiName + '.js-meta.xml', 'Source' => metaXml }
            }
        };

        MockedCalloutsFactory factory = MockedCalloutsFactory.getInstance();
        factory.mockDefaultRequest().withResponseBody(JSON.serialize(toolingApiResponse));
        factory.mock();

        LwcComponentSourceAction.Request req = new LwcComponentSourceAction.Request();
        req.componentApiName = componentApiName;

        Test.startTest();
        List<LwcComponentSourceAction.Response> responses = LwcComponentSourceAction.getComponentSource(
            new List<LwcComponentSourceAction.Request>{ req }
        );
        Test.stopTest();

        Assert.areEqual(1, responses.size());
        LwcComponentSourceAction.Response response = responses[0];
        Assert.areEqual(html, response.html);
        Assert.areEqual(js, response.js);
        Assert.areEqual(metaXml, response.metaXml);
    }
}
