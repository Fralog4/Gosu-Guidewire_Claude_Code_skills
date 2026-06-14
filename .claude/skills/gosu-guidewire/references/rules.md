# Guidewire Rule Engine Patterns

Guidewire rules separate business logic from application code.
Rules are Gosu classes with `@Export` that the framework discovers and executes.

---

## Rule Types

| Type | Purpose | Product |
|------|---------|---------|
| **Validation** | Block submission/save if conditions fail | PC, CC, BC |
| **Underwriting (UW)** | Block/flag policies based on risk | PC |
| **Assignment** | Auto-assign activities/claims to users | PC, CC |
| **Workflow** | Drive process state transitions | PC, CC |
| **Pre-update** | Execute before entity saves | PC, CC, BC |

---

## Validation Rule

```gosu
// ValidationRule_ClaimEffectiveDate.gs
@Export
class ValidationRule_ClaimEffectiveDate {

  function validateLossDate(claim : Claim) : ValidationResult {
    if (claim.LossDate > Date.Today) {
      return ValidationResult.create(
          "LossDate",
          ValidationLevel.TC_ERROR,
          displaykey.Validation.Claim.LossDateInFuture
      )
    }
    if (claim.LossDate < Date.Today.addYears(-3)) {
      return ValidationResult.create(
          "LossDate",
          ValidationLevel.TC_WARNING,
          displaykey.Validation.Claim.LossDateVeryOld
      )
    }
    return null
  }
}
```

**ValidationLevel values:**
- `TC_ERROR` — blocks save/submit
- `TC_WARNING` — allows save with warning
- `TC_INFORMATION` — informational only

---

## Underwriting Rule

```gosu
// UWRule_PriorLosses.gs
@Export
class UWRule_PriorLosses {

  function evaluate(period : PolicyPeriod) : UWIssue[] {
    var issues : List<UWIssue> = {}

    var priorLossCount = period.Policy.Account.PriorLossCount
    if (priorLossCount > 3) {
      issues.add(UWIssue.create(
          "ExcessivePriorLosses",
          UWIssueSeverity.TC_BLOCKSISSUANCE,
          displaykey.UWRule.PriorLosses.ExcessiveLosses(priorLossCount)
      ))
    } else if (priorLossCount > 1) {
      issues.add(UWIssue.create(
          "MultiplePriorLosses",
          UWIssueSeverity.TC_INFORMATIONAL,
          displaykey.UWRule.PriorLosses.MultipleLosses(priorLossCount)
      ))
    }
    return issues.toTypedArray()
  }
}
```

**UWIssueSeverity values:**
- `TC_BLOCKSISSUANCE` — prevents policy issuance
- `TC_BLOCKSQUOTING` — prevents quoting
- `TC_INFORMATIONAL` — informational, does not block

---

## Assignment Rule

```gosu
// AssignmentRule_HighValueClaim.gs
@Export
class AssignmentRule_HighValueClaim {

  function assignClaim(claim : Claim) : User {
    if (claim.TotalIncurredNet > 100_000bd) {
      // Assign to senior adjuster group
      return GroupUtil.getSeniorAdjuster(claim.AssignedGroup)
    }
    return null   // null = use default assignment
  }
}
```

---

## Pre-Update Rule

```gosu
// PreUpdateRule_PolicyAudit.gs
@Export
class PreUpdateRule_PolicyAudit {

  function beforeUpdate(policy : Policy) {
    if (policy.isFieldChanged("Status")) {
      var entry = new AuditLog()
      entry.Entity    = "Policy"
      entry.EntityId  = policy.PublicID
      entry.Field     = "Status"
      entry.OldValue  = policy.getOriginalValue("Status") as String
      entry.NewValue  = policy.Status.Code
      entry.ChangedBy = User.util.CurrentUser.DisplayName
    }
  }
}
```

---

## Common Patterns

### Checking field changes in pre-update rules
```gosu
if (entity.isFieldChanged("FieldName")) {
  var oldVal = entity.getOriginalValue("FieldName")
  var newVal = entity.FieldName
}
```

### Null-safe rule logic
```gosu
// Always guard against null before accessing related entities
var address = period.Policy?.Account?.PrimaryAddress
if (address == null) {
  return null   // or return a validation error
}
```

### Returning multiple issues from a single rule
```gosu
var issues : List<UWIssue> = {}

if (conditionA) { issues.add(UWIssue.create(...)) }
if (conditionB) { issues.add(UWIssue.create(...)) }

return issues.toTypedArray()
```

---

## Checklist for Rule Classes

- `@Export` annotation present
- Returns `null` (not empty list) when no issue found (for single-result rules)
- Uses `displaykey.*` for all messages — never hardcoded strings
- Null-safe navigation before accessing related entities
- Descriptive class name: `<RuleType>Rule_<Subject>.gs`
