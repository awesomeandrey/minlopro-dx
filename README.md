# Minlopro DX

<span>[![Create Scratch Org](https://github.com/awesomeandrey/minlopro-dx/actions/workflows/create-scratch-org.yml/badge.svg)](https://github.com/awesomeandrey/minlopro-dx/actions/workflows/create-scratch-org.yml)</span>
<span>[![Deploy Source](https://github.com/awesomeandrey/minlopro-dx/actions/workflows/run-deployment.yml/badge.svg)](https://github.com/awesomeandrey/minlopro-dx/actions/workflows/run-deployment.yml)</span>
<span>[![Reset Destructive Manifests](https://github.com/awesomeandrey/minlopro-dx/actions/workflows/reset-destructive-manifests.yml/badge.svg)](https://github.com/awesomeandrey/minlopro-dx/actions/workflows/reset-destructive-manifests.yml)</span>

## About

<img src="assets/images/MinloproAppLogoMin.png" alt="Minlopro" width="50">

This repository serves as a blueprint for a typical Salesforce project built on Free Developer Org.
It includes various proof-of-concept implementations and CI/CD automations,
along with an example Digital Experience site (aka Community) available at https://minlopro-dx-dev-ed.develop.my.site.com/digex/s/.

## Documentation

For more information on setting up the project and its processes, please see the project's wiki: [https://github.com/awesomeandrey/minlopro-dx/wiki](https://github.com/awesomeandrey/minlopro-dx/wiki).

## 🔁 Switching to a New Org

When moving this project to a new org (e.g. a freshly created **Free Developer Org**), a number of
org-level **features/settings need to be configured by hand**, since they aren't deployable via the
Metadata API and don't live in version control. Use this checklist to reconcile the org before and after
deploying `src/`.

### Pre-Deployment Steps

1. Enable **Person Accounts** (this creates the `__pc` fields referenced by the metadata).
2. Enable **Omni-Channel**.
3. Enable **Digital Experience sites**, and turn on the **"Enable ExperienceBundle Metadata API"** setting.
4. Enable **Einstein Bots**.
5. Enable **Knowledge**, and set its OWD to **Public Read/Write** for both internal and external.
6. Enable **Force.com Sites**.
7. Enable **Single Sign-On**, with **SAML** enabled.
8. Enable **Multi-Currency**, and add the two additional currencies with their conversion rates.
9. Enable **User Access Policies** (under User Management).

### ✅ Post-Deployment Steps

1. Enable **Messaging** and activate all **Messaging Channels**.
2. Publish all **Embedded Service Deployments**.
3. 🔑 Obtain the client ID/secret from the external system and fill in the actual credential values on the
   deployed **Named Credential** / **External Credential** / **External Auth Identity Provider** / **Auth
   Provider** records.
4. Migrate **Knowledge Articles** from the previous org to the new one via a custom script.
5. Create the **QA** and **INT** users and align their settings via the custom scripts in
   [`scripts/deploy/post/apex/`](scripts/deploy/post/apex) (`1_set_up_qa_user.apex`, `1_set_up_int_user.apex`).
6. Configure the **Sentiment Analysis** component by adding the **AWS Cognito** credentials to its
   corresponding **External Credential**.
7. Update the **webhook endpoint** to point to the new org's public endpoint.
8. Navigate to **External Data Sources** and run the **"Validate and Sync"** action.
9. Configure **Single Sign-On** with **AWS IAM Identity Center**: open the corresponding SSO setting ->
   **"Download Metadata"** -> upload the XML to the application settings in AWS, and make sure to update
   the **ACS URL** to point to the DigEx login URL.
10. In the DigEx **Administration** section, verify the **sender email address**.
11. Verify the **org-wide email address**.
12. Deactivate the secondary **System Administrator** user: remove them as default lead creator/owner, from
    case assignment and escalation rules, and from any other settings referencing them.
