# PCF (Page Configuration File) Patterns

PCF files (`.pcf`) define the UI layer in Guidewire InsuranceSuite.
They bind to Gosu helper classes and use Gosu expressions for conditions and values.

---

## PCF Structure Overview

```xml
<?xml version="1.0"?>
<PCF
  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
  xsi:noNamespaceSchemaLocation="../../../../../../pcf.xsd">

  <Page
    id="PolicySummary_pg"
    title="displaykey.Web.Policy.Summary.Title"
    xmlns:gw="http://guidewire.com/pcf">

    <Screen>
      <PanelRef def="PolicySummary_pnl" />
    </Screen>

    <Code><![CDATA[
      uses gw.api.web.policy.PolicySummaryHelper

      var _helper : PolicySummaryHelper

      function init(policy : Policy) {
        _helper = new PolicySummaryHelper(policy)
      }
    ]]></Code>
  </Page>

</PCF>
```

---

## PCF Helper Class (Gosu)

Keep logic out of PCF files — use a Gosu helper class.

```gosu
// PolicySummaryHelper.gs
class PolicySummaryHelper {

  private var _policy : Policy

  construct(policy : Policy) {
    _policy = policy
  }

  property get PolicyNumber() : String {
    return _policy.PolicyNumber
  }

  property get TotalPremiumDisplay() : String {
    return _policy.LatestPeriod.TotalPremiumRPT.render()
  }

  property get CanEdit() : boolean {
    return _policy.Status == PolicyStatus.TC_INFORCE
        and User.util.CurrentUser.hasPermission(SystemPermissionType.TC_EDITPOLICY)
  }
}
```

**Rules:**
- PCF files should contain minimal Gosu — delegate to helper classes
- Helpers should be in `gw.api.web.*` or a matching package
- Use `displaykey.*` for all labels and titles in PCF
- Use `visible` and `editable` attributes for conditional rendering

---

## Conditional Visibility

```xml
<!-- Visible only for high-risk policies -->
<InputSet
  visible="CurrentLocation.Policy.IsHighRisk">
  ...
</InputSet>

<!-- Editable only by certain roles -->
<Input
  label="displaykey.Web.Policy.Premium"
  value="CurrentLocation.Policy.TotalPremium"
  editable="CurrentLocation.Policy.CanEdit" />
```

---

## Invoking Actions

```xml
<ToolbarButton
  id="FlagForReview_btn"
  label="displaykey.Web.Policy.FlagForReview"
  action="CurrentLocation.flagForReview()"
  available="not CurrentLocation.Policy.NeedsReview" />
```

---

## InputSet and Detail Panels

```xml
<PanelDef id="PolicyBasicInfo_pnl">
  <DetailViewPanel>
    <InputColumn>
      <Input
        label="displaykey.Web.Policy.PolicyNumber"
        value="CurrentLocation.PolicyNumber"
        editable="false" />
      <Input
        label="displaykey.Web.Policy.EffectiveDate"
        value="CurrentLocation.Policy.EffectiveDate"
        editable="CurrentLocation.CanEdit" />
    </InputColumn>
  </DetailViewPanel>
</PanelDef>
```

---

## Best Practices

| Do | Don't |
|----|-------|
| Delegate logic to helper classes | Write complex logic in PCF `<Code>` blocks |
| Use `displaykey.*` for all strings | Hardcode strings in PCF attributes |
| Use `visible` / `editable` for conditions | Use `rendered` for hiding (use `visible`) |
| Keep PCF files focused on layout | Mix business logic with layout |
