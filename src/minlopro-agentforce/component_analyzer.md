# 🧠 Component Analyzer — Agentforce Exercise

Learning log for a hands-on Agentforce / Prompt Builder exercise built into this
package. ✨

## Goal

A button in the `workspace` LWC analyzes the currently selected POC component's
source (HTML/JS/CSS) via a GenAI Prompt Template, and shows a plain-language
summary plus a list of referenced standard (`lightning-*`) and custom (`c-*`)
components in a modal.

Scope for v1 (decided up front): direct **GenAI Prompt Template invocation from
Apex** — no Agent Script / `AiAuthoringBundle`, no Agent API, no Einstein Agent
User. HTML/JS/CSS only — the component's related Apex class is out of scope.

## Architecture (current)

- **`workspace.js`/`workspace.html`** (package `minlopro`) only know how to open
  the modal — `handleAnalyzeClick` passes `componentApiName` and nothing else.
  No fetching, no loading state, no error handling lives in `workspace` itself.
- **`componentAnalysisModal`** (package `minlopro-agentforce`, `extends LightningModal`)
  is fully self-contained: it triggers its own analysis call in `connectedCallback`,
  tracks `loading`/`data`/`error`, and renders a `c-stencil-skeleton` while
  loading, `c-error-alert` on failure, or the summary + component-list result
  (with a raw-text fallback if the eventual Apex response isn't valid JSON).
- **Package placement is now a pure organizational choice, not a hard
  constraint** — confirmed `src:push`/`deploy.sh` always run a single
  `sf project deploy start` over the whole project, so cross-package static
  `@salesforce/apex`/`@salesforce/customPermission`/`c/...` references resolve
  fine regardless of `sfdx-project.json` order. (An earlier version of this doc
  said otherwise and over-engineered around it with dynamic imports — reverted.)
  Given that, the upcoming Apex controller + source service should live
  alongside the modal in **`minlopro-agentforce`**, since that's what will
  statically import them.
- Shared **`stencilSkeleton`** component (`minlopro-core`) was extended with an
  optional `height` passthrough (default unchanged, so other consumers —
  `orgLimits`, `gPanel`, `digExRunningUserInfo` — are unaffected), a bigger
  `slds-text-body_regular` caption, and a vibrating `lightning-dynamic-icon
type="eq"` for a more lively loading state.

## Milestones

- [x]   1. `componentAnalysisModal` LWC — self-contained loading/error/result states.
- [x]   2. "Analyze with Agentforce" button in `workspace.html`'s button group,
       labeled with an `utility:einstein` icon; `workspace.js` just opens the modal.
- [x]   3. `fetchAnalysis()` placeholder (in the modal) returns mock data with a
       simulated `waitAsync(2500)` delay — not yet wired to real Apex/Prompt Builder.
- [x]   4. Loading UX polish on the shared `stencilSkeleton` component (thicker
       bars, bigger themed caption text, vibrating eq icon).
- [ ]   5. Author & hand-test `Component_Code_Analysis` free-form prompt template
       in Prompt Builder (package: `minlopro-agentforce`); capture its generated
       "Apex" invocation snippet.
- [ ]   6. `ComponentSourceService` + `ComponentSourceDto` (+ tests, package:
       `minlopro-agentforce`) — Tooling API retrieval of the selected component's
       LWC bundle HTML/JS/CSS.
- [ ]   7. `ComponentAnalyzerController` + `ComponentAnalysisResult` (+ tests,
       package: `minlopro-agentforce`) — wire source retrieval into the prompt
       template call; replace `fetchAnalysis()` in `componentAnalysisModal.js`
       with a real `@salesforce/apex` call.
- [ ]   8. `IsComponentAnalyzerUser` custom permission + permission set wiring —
       gates the "Analyze with Agentforce" button in `workspace.js`.
- [ ]   9. Deploy, assign permission set, verify end-to-end in-org.

### Notes / gotchas discovered along the way

- The analyze button is currently always enabled whenever a real component is
  selected (disabled only when `selectedComponentName` is empty) — see
  `isAnalyzeDisabled` in `workspace.js`.
- Everything through milestone 4 has been pushed to the scratch org and
  verified visually (button → modal → stencil → placeholder result).
