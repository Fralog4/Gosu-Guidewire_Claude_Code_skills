---
name: gosu-guidewire
description: Guidewire InsuranceSuite Gosu patterns — entity enhancements, TypeKey/TypeList, PCF, rule engine, Gosu templates, bundles, and DisplayKeys. Use for PolicyCenter, ClaimCenter, and BillingCenter development.
---

# Gosu for Guidewire InsuranceSuite

## When to Use
- Working with PCF files (`.pcf`)
- Writing or modifying entity enhancements (`.gsx`)
- Rule engine files (Validation, Underwriting, Assignment)
- Gosu Templates (`.gst`)
- TypeKey / TypeList usage
- Bundle and transaction management
- DisplayKey and localization

---

## Entity Enhancements

The primary pattern for adding business logic to Guidewire entities.

```gosu
// PolicyEnhancement.gsx
enhancement PolicyEnhancement : entity.Policy {

  // Computed property
  property get TotalPremium() : BigDecimal {
    return this.Lines.sum(\ l -> l.TotalCostRPT.Amount)
  }

  // Boolean computed property
  property get IsEligibleForDiscount() : boolean {
    return this.Account.PriorPoliciesCount > 2
        and this.Status == PolicyStatus.TC_INFORCE
  }

  // Method
  function flagForReview(reason : String) {
    this.ReviewReason = reason
    this.NeedsReview  = true
  }
}
```

**Rules:**
- One enhancement file per entity type
- File name: `<EntityName>Enhancement.gsx`
- Always prefix the enhanced type with `entity.`
- Use `this` to refer to the enhanced entity instance
- Do not modify unrelated entities from an enhancement

---

## TypeKey and TypeList

TypeKeys are strongly typed enum values — never use raw strings.

```gosu
// ✅ TypeKey constants
if (policy.Status   == PolicyStatus.TC_INFORCE)   { ... }
if (claim.State     == ClaimState.TC_OPEN)         { ... }
if (activity.Status == ActivityStatus.TC_COMPLETE) { ... }

// ✅ Iterate all values in a TypeList
for (status in typekey.PolicyStatus.AllTypeKeys) {
  print("${status.Code} — ${status.DisplayName}")
}

// ✅ Lookup from a string (e.g., from XML/JSON)
var key = typekey.PolicyStatus.get(stringValue)
if (key != null) {
  policy.Status = key
}

// ❌ Never hardcode TypeKey string literals
if (policy.Status == "inforce") { }   // will not compile or will fail
```

---

## Bundle / Transaction Management

All entity writes must occur inside a bundle.

```gosu
// ✅ Create a new bundle explicitly
gw.transaction.Transaction.runWithNewBundle(\ bundle -> {
  var policy = bundle.load(Policy, policyId)
  policy.ReviewFlag = true
})

// ✅ Add new entities to the bundle
gw.transaction.Transaction.runWithNewBundle(\ bundle -> {
  var note = bundle.add(new Note())
  note.Body   = "Auto-generated note"
  note.Author = User.util.CurrentUser
})

// In PCF / rule contexts, the bundle is managed by the framework —
// entities retrieved via the PCF or rule APIs are already in the active bundle.

// ❌ Modifying an entity outside any bundle
policy.ReviewFlag = true   // throws if no active bundle
```

---

## Validation Rules

```gosu
// ValidationRule_PolicyEffectiveDate.gs
@Export
class ValidationRule_PolicyEffectiveDate {

  function validateEffectiveDate(period : PolicyPeriod) : ValidationResult {
    if (period.EditEffectiveDate < Date.Today) {
      return ValidationResult.create(
          "EditEffectiveDate",
          ValidationLevel.TC_ERROR,
          displaykey.Validation.Policy.EffectiveDateInPast
      )
    }
    return null  // no issue
  }
}
```

---

## Underwriting Rules

```gosu
// UWRule_HighValueProperty.gs
@Export
class UWRule_HighValueProperty {

  function evaluate(period : PolicyPeriod) : UWIssue[] {
    var issues : List<UWIssue> = {}

    for (dwelling in period.HomeownersLine.Dwellings) {
      if (dwelling.ReplacementCost > 2_000_000bd) {
        issues.add(UWIssue.create(
            "HighValueProperty",
            UWIssueSeverity.TC_BLOCKSISSUANCE,
            displaykey.UWRule.HighValueProperty.Description
        ))
      }
    }
    return issues.toTypedArray()
  }
}
```

---

## Gosu Templates (.gst)

Generate text output (emails, letters, reports). Parameters are typed.

```gosu
<%@ template params="policy : entity.Policy, recipient : String" %>
Dear ${recipient},

Your policy ${policy.PolicyNumber} is now active.

  Effective Date  : ${policy.LatestPeriod.EditEffectiveDate.ShortFormat}
  Expiration Date : ${policy.LatestPeriod.ExpirationDate.ShortFormat}
  Total Premium   : ${policy.LatestPeriod.TotalPremiumRPT.render()}

Coverage lines:
<% for (line in policy.LatestPeriod.Lines) { %>
  - ${line.PatternCode}
<% } %>

Thank you for choosing us.
```

---

## DisplayKeys

Externalized, localizable strings for all UI-facing content.

```gosu
// ✅ Use DisplayKeys
throw new DisplayableException(displaykey.Web.Policy.NotFound(policyId))
label.Value = displaykey.Web.Account.Summary.Title

// ✅ With parameters (defined in .properties files)
var msg = displaykey.Web.Claim.StatusChanged(claim.ClaimNumber, newStatus)

// ❌ Hardcoded strings — not localizable
label.Value = "Account Summary"
throw new Exception("Policy not found: " + policyId)
```

---

## Querying Entities

```gosu
uses gw.api.database.Query

// Find by public ID
var policy = Query.make(Policy)
    .compare("PublicID", Equals, "pc:1")
    .select()
    .first()

// Find with multiple criteria
var openClaims = Query.make(Claim)
    .compare("State",      Equals, ClaimState.TC_OPEN)
    .compare("AssignedTo", Equals, User.util.CurrentUser)
    .select()
    .toList()

// Null-safe entity navigation
var city = policy?.Account?.PrimaryAddress?.City ?: ""
```

---

See also:
- [PCF patterns](references/pcf.md)
- [Rule engine patterns](references/rules.md)
- [Entity patterns](references/entities.md)
