<!-- This file is auto-generated. if you do not want it to be overwritten, set TRUE in the line below -->
<!-- DO_NOT_OVERWRITE_DOC=FALSE -->

# Minlopro - DigEx 😊 - Capture Sentiment

## Flow Diagram

```mermaid
%% If you read this, your Markdown visualizer does not handle MermaidJS syntax.
%% - If you are in VS Code, install extension `Markdown Preview Mermaid Support` at https://marketplace.visualstudio.com/items?itemName=bierner.markdown-mermaid
%% - If you are using sfdx-hardis, try to define env variable `MERMAID_MODES=cli,docker` ,then run again the command to regenerate markdown with SVG images.
%% - If you are within a Zensical site, define the mermaid custom fence in `mkdocs.yml` as described in https://zensical.org/docs/
%% - As a last resort, you can copy-paste this MermaidJS code into https://mermaid.live/ to see the flow diagram

flowchart TB
START(["START<br/><b>Screen Flow</b>"]):::startClass
click START "#general-information" "1720062403"

Screen_1(["💻 <em></em><br/>Screen 1 - Intake Form"]):::screens
click Screen_1 "#screen_1" "1428635594"

Screen_2(["💻 <em></em><br/>Screen 2 - reCAPTCHA Step"]):::screens
click Screen_2 "#screen_2" "2020934880"

Screen_3(["💻 <em></em><br/>Screen 3 - Thank You"]):::screens
click Screen_3 "#screen_3" "2736585962"

Screen_1 --> Screen_2
Screen_2 --> Screen_3
Screen_3 --> END_Screen_3
START -->  Screen_1
END_Screen_3(( END )):::endClass


classDef actionCalls fill:#D4E4FC,color:black,text-decoration:none,max-height:100px
classDef assignments fill:#FBEED7,color:black,text-decoration:none,max-height:100px
classDef collectionProcessors fill:#F0E3FA,color:black,text-decoration:none,max-height:100px
classDef customErrors fill:#FFE9E9,color:black,text-decoration:none,max-height:100px
classDef decisions fill:#FDEAF6,color:black,text-decoration:none,max-height:100px
classDef loops fill:#FDEAF6,color:black,text-decoration:none,max-height:100px
classDef recordCreates fill:#FFF8C9,color:black,text-decoration:none,max-height:100px
classDef recordDeletes fill:#FFF8C9,color:black,text-decoration:none,max-height:100px
classDef recordLookups fill:#EDEAFF,color:black,text-decoration:none,max-height:100px
classDef recordRollbacks fill:#FFF8C9,color:black,text-decoration:none,max-height:100px
classDef recordUpdates fill:#FFF8C9,color:black,text-decoration:none,max-height:100px
classDef screens fill:#DFF6FF,color:black,text-decoration:none,max-height:100px
classDef subflows fill:#D4E4FC,color:black,text-decoration:none,max-height:100px
classDef startClass fill:#D9F2E6,color:black,text-decoration:none,max-height:100px
classDef endClass fill:#F9BABA,color:black,text-decoration:none,max-height:100px
classDef transforms fill:#FDEAF6,color:black,text-decoration:none,max-height:100px


```

<!-- Flow description -->

## General Information

|<!-- -->|<!-- -->|
|:---|:---|
|Process Type|Flow|
|Label|Minlopro - DigEx 😊 - Capture Sentiment|
|Status|Active|
|Description|Simple screen flow user interacts with on DigEx experience site.|
|Environments|Default|
|Interview Label|Minlopro - DigEx - Capture Sentiment {!$Flow.CurrentDateTime}|
|Run In Mode|User Mode|
|BuilderType (PM)|LightningFlowBuilder|
|CanvasMode (PM)|AUTO_LAYOUT_CANVAS|
|OriginBuilderType (PM)|LightningFlowBuilder|
|Connector|[Screen_1](#screen_1)|
|Next Node|[Screen_1](#screen_1)|


## Variables

|Name|Data Type|Is Collection|Is Input|Is Output|Object Type|Description|
|:-- |:--:|:--:|:--:|:--:|:--:|:--  |
|referrer_code|String|⬜|✅|⬜|<!-- -->|Supposed to be passed in URL as param|


## Formulas

|Name|Data Type|Expression|Description|
|:-- |:--:|:-- |:--  |
|hasValidReferrerCode|Boolean|AND(<br/>    NOT(ISBLANK({!referrer_code})),<br/>    REGEX({!referrer_code}, '[0-9]+')<br/>)|<!-- -->|
|intakeFormBannerText|String|'Heads up: To pass your referral code into this form, add it to the end of the page URL, for example ?referrer_code=123456.'|<!-- -->|
|thankYouForSubmissionText|String|'Thanks for fulfilling the form! Appreciate it.'|<!-- -->|


## Flow Nodes Details

### Screen_1

|<!-- -->|<!-- -->|
|:---|:---|
|Type|Screen|
|Label|Screen 1 - Intake Form|
|Allow Back|⬜|
|Allow Finish|✅|
|Allow Pause|⬜|
|Next Or Finish Button Label|Move On!|
|Show Footer|✅|
|Show Header|✅|
|Stage Reference|Intake_Form_Stage|
|Connector|[Screen_2](#screen_2)|


#### Screen_1_Banner

|<!-- -->|<!-- -->|
|:---|:---|
|Extension Name|flowruntime:message|
|Field Type|Component Instance|
|Inputs On Next Nav To Assoc Scrn|Use Stored Values|
|Is Required|✅|
|Store Output Automatically|✅|
|Style Properties|verticalAlignment:<br/>&nbsp;&nbsp;stringValue: top<br/>width:<br/>&nbsp;&nbsp;stringValue: 12<br/>|
|Visibility Rule|conditionLogic: and<br/>conditions:<br/>&nbsp;&nbsp;leftValueReference: hasValidReferrerCode<br/>&nbsp;&nbsp;operator: EqualTo<br/>&nbsp;&nbsp;rightValue:<br/>&nbsp;&nbsp;&nbsp;&nbsp;booleanValue: false<br/>|
|messageType (input)|info|
|messageContent (input)|intakeFormBannerText|




#### HowAreYouText

|<!-- -->|<!-- -->|
|:---|:---|
|Field Text|<p style="text-align: center;"><br></p><p style="text-align: center;"><span style="font-size: 20px;">How are you today, </span><strong style="font-size: 20px;">{!$User.FirstName} {!$User.LastName}?<span class="ql-cursor">﻿</span></strong></p><p style="text-align: center;"><br></p>|
|Field Type|Display Text|
|Style Properties|verticalAlignment:<br/>&nbsp;&nbsp;stringValue: top<br/>width:<br/>&nbsp;&nbsp;stringValue: 12<br/>|




#### ReferrerCodeText

|<!-- -->|<!-- -->|
|:---|:---|
|Field Text|<p style="text-align: center;"><span style="font-size: 14px; color: light-dark(rgb(24, 24, 24), rgb(229, 229, 229));">Got referrer code from URL: </span><strong style="font-size: 14px; color: light-dark(rgb(24, 24, 24), rgb(229, 229, 229));">{!referrer_code}</strong></p>|
|Field Type|Display Text|
|Style Properties|verticalAlignment:<br/>&nbsp;&nbsp;stringValue: top<br/>width:<br/>&nbsp;&nbsp;stringValue: 12<br/>|
|Visibility Rule|conditionLogic: and<br/>conditions:<br/>&nbsp;&nbsp;leftValueReference: hasValidReferrerCode<br/>&nbsp;&nbsp;operator: EqualTo<br/>&nbsp;&nbsp;rightValue:<br/>&nbsp;&nbsp;&nbsp;&nbsp;booleanValue: true<br/>|




#### MoodSelection

|<!-- -->|<!-- -->|
|:---|:---|
|Data Type|String|
|Choice References|- mood_FeelGood<br/>- mood_ImOnTopOfTheWorld<br/>- mood_CouldBeBetter<br/>- mood_IJustWantToBotherAdmin<br/>|
|Field Text|What is your mood today?|
|Field Type|Radio Button Group|
|Inputs On Next Nav To Assoc Scrn|Use Stored Values|
|Is Required|✅|
|Style Properties|verticalAlignment:<br/>&nbsp;&nbsp;stringValue: top<br/>width:<br/>&nbsp;&nbsp;stringValue: 12<br/>|




### Screen_2

|<!-- -->|<!-- -->|
|:---|:---|
|Type|Screen|
|Label|Screen 2 - reCAPTCHA Step|
|Allow Back|✅|
|Allow Finish|✅|
|Allow Pause|⬜|
|Next Or Finish Button Label|Let's Go|
|Show Footer|✅|
|Show Header|✅|
|Stage Reference|reCAPTCHA_Verification_Stage|
|Connector|[Screen_3](#screen_3)|


#### recaptcha_lwc

|<!-- -->|<!-- -->|
|:---|:---|
|Extension Name|c:digExReCaptchaFlowScreen|
|Field Type|Component Instance|
|Inputs On Next Nav To Assoc Scrn|Use Stored Values|
|Is Required|✅|
|Store Output Automatically|✅|
|Style Properties|verticalAlignment:<br/>&nbsp;&nbsp;stringValue: top<br/>width:<br/>&nbsp;&nbsp;stringValue: 12<br/>|




### Screen_3

|<!-- -->|<!-- -->|
|:---|:---|
|Type|Screen|
|Label|Screen 3 - Thank You|
|Allow Back|⬜|
|Allow Finish|✅|
|Allow Pause|⬜|
|Next Or Finish Button Label|Done|
|Show Footer|✅|
|Show Header|✅|
|Stage Reference|Thank_You_Stage|


#### Screen_3_ThankYouBanner

|<!-- -->|<!-- -->|
|:---|:---|
|Extension Name|flowruntime:message|
|Field Type|Component Instance|
|Inputs On Next Nav To Assoc Scrn|Use Stored Values|
|Is Required|✅|
|Store Output Automatically|✅|
|Style Properties|verticalAlignment:<br/>&nbsp;&nbsp;stringValue: top<br/>width:<br/>&nbsp;&nbsp;stringValue: 12<br/>|
|messageType (input)|success|
|messageContent (input)|thankYouForSubmissionText|








___

_Documentation generated from branch develop by [sfdx-hardis](https://sfdx-hardis.cloudity.com), featuring [salesforce-flow-visualiser](https://github.com/toddhalfpenny/salesforce-flow-visualiser)_