# 📡 Platform Events 101 (POC)

A hands-on POC for three Platform Event (PE) mechanics that are hard to internalize from docs alone:
trigger/callback Apex handlers, retryable exceptions (`EventBus.RetryableException`), and resume
checkpoints (`setResumeCheckpoint()`).

**Use case:** a pseudo car dealership. `Car__c` is the inventory; `CarSaleEvent__e` represents a
sale. A playground LWC composes and publishes batches of sale events, and a trigger handler reacts
to them by decrementing inventory — retrying on transient failures, giving up gracefully on
poison-pill events.

Preview:
![platformEvents101Tab preview](../../assets/demo/platform-events-101/Car_Sale_Playground.png)

## 🧱 What's built

- **`Car__c`** / **`CarSaleEvent__e`** — the inventory object and its matching Platform Event.
- **`platformEvents101Tab`** — playground LWC to compose and publish `CarSaleEvent__e` batches,
  manage Car inventory, and watch handler output live via an embedded Log Monitor.
- **`TH_CarSaleEvent_ProcessSale`** / **`TH_Car_LogInventoryChanges`** — the trigger handlers:
  match-and-decrement with retry/checkpoint/dead-letter handling, and inventory-change logging.
- **`CarSalePlaygroundControllerTest`** — Apex test coverage for all of the above (happy path,
  oversell → retry, max-retries-exceeded → dead letter, unknown model, inventory-change logging).

## 📚 Useful docs

- [Comparing setResumeCheckpoint() and EventBus.RetryableException](https://developer.salesforce.com/docs/platform/platform-events/guide/platform-events-subscribe-compare-checkpoint-retryable.html) —
  the core distinction this exercise is built around: a checkpoint keeps already-committed DML, a
  retryable exception rolls back everything since the last checkpoint.
