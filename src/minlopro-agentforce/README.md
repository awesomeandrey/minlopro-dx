# 🤖 Agentforce

A playground for practising [Agentforce](https://help.salesforce.com/s/articleView?id=ai.agentforce_overview.htm)
tooling — Prompt Builder, prompt templates, and the permissions/data model needed to run them against real records.

## 🧱 What's built

- **Component Analyzer** — an **Analyze with Agentforce** button on the Workspace LWC (`c-workspace`, package `minlopro`) that opens a modal and asks `ComponentAnalyzerController` to resolve the `LWC_Technical_Overview` Prompt Template for whichever POC component is selected. Prompt Builder calls `LwcComponentSourceAction` itself (wired in as an Apex data provider) to pull that component's HTML/JS/meta.xml via the Tooling API, and the resulting LLM-generated technical overview comes back as HTML that the modal renders with `lightning-formatted-rich-text`.

## 📚 Useful docs

- [Agentforce Labs](https://labs.agentforce.com/)
- [Invoke Prompt Templates from Flow, Apex, or the REST API](https://developer.salesforce.com/blogs/2024/04/invoke-prompt-templates-from-flow-apex-or-the-rest-api)
