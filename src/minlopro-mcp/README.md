# Hosted MCP Servers

Useful resources:

- https://developer.salesforce.com/docs/platform/hosted-mcp-servers/guide/create-external-client-app.html
- https://developer.salesforce.com/blogs/2026/05/connect-claude-with-salesforce-hosted-mcp-servers

## ⚠️ The `MCP` OAuth Scope Can't Be Deployed on a New Org

`unpackaged/extlClntAppOauthSettings` declares the `MCP`
scope (alongside `RefreshToken`) for the **MinloproSalesforceMcp** External Client App — this is kept as source for
documentation purposes, but as of this restriction it's **excluded from [`manifests/package.xml`](../../manifests/package.xml)**
and no longer deployed: Salesforce blocks granting the `MCP` scope to a hand-authored/newly-created External Client
App via the Metadata API. Only apps that already had the scope before this restriction keep working (grandfathered
through December 8, 2027); for any new org, the scope must instead be configured by registering the agent via the
**Headless Toolkit App**, which creates/configures the External Client App's OAuth settings in the background. See
this as the **Post-Deployment Step** for new orgs in the root [`README.md`](../../README.md).

## Sample Named Query API

https://developer.salesforce.com/blogs/2025/06/named-query-api-simplifies-data-access-for-agents-and-apps

`../services/data/v65.0/named/query/EventLogFileCountsByMonthAndType`
