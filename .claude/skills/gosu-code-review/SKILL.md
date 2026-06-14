---
name: gosu-code-review
description: Code review checklist for Gosu — null safety, block/lambda idioms, enhancement patterns, naming, performance, and Guidewire best practices. Use when asked to "review", "check", or "refactor" Gosu code.
---

# Gosu Code Review

## When to Use
- "review this Gosu code" / "code review" / "check this PR"
- "refactor" / "clean this up" / "improve"
- Before merging a Gosu change in a Guidewire project
- Reviewing enhancements, rules, PCF, or service classes

## Review Strategy

1. **Scan** — understand intent and scope of the code
2. **Checklist pass** — apply relevant categories below
3. **Report** — Critical → Important → Code Smell → Good

---

## Null Safety

```gosu
// ❌ NPE chain — will throw if any segment is null
var city = policy.Account.PrimaryAddress.City

// ✅ Safe navigation
var city = policy?.Account?.PrimaryAddress?.City ?: ""
```

**Flags:**
- Chained property access without `?.`
- Missing `?: defaultValue` after nullable chain
- Explicit `!= null` checks where `?.` would be cleaner
- Calling methods on a result that could be null (e.g., `.firstWhere()` return value)

---

## Block / Lambda Idioms

```gosu
// ❌ Imperative Java-style loop
var result = new ArrayList<String>()
for (item in items) {
  if (item.Active) {
    result.add(item.Name)
  }
}

// ✅ Idiomatic Gosu
var result = items
    .where(\ i -> i.Active)
    .map(\   i -> i.Name)
    .toList()
```

**Flags:**
- Manual `for` loop that could use `.where()` / `.map()` / `.reduce()`
- `new ArrayList<>()` populated in a loop
- `.where(...).Count > 0` → prefer `.hasMatch(...)`
- `.where(...).first()` → prefer `.firstWhere(...)`

---

## Enhancements

```gosu
// ❌ Java-style static utility class
class PolicyUtils {
  static function isHighRisk(policy : Policy) : boolean { ... }
}

// ✅ Enhancement on the type itself
enhancement PolicyEnhancement : entity.Policy {
  property get IsHighRisk() : boolean { ... }
}
```

**Flags:**
- Static utility methods that could be enhancement methods or properties
- Enhancements that have side effects on external state (anti-pattern)
- Enhancement file not named `<Type>Enhancement.gsx`
- Multiple types enhanced in a single file

---

## Naming Conventions

| Element          | Convention        | Example                    |
|------------------|-------------------|----------------------------|
| Class            | PascalCase        | `PolicyCalculator`         |
| Property         | PascalCase        | `FirstName`, `IsActive`    |
| Function         | camelCase         | `calculatePremium()`       |
| Local variable   | camelCase         | `var totalAmount`          |
| Private field    | `_camelCase`      | `_policyService`           |
| Enhancement file | `<Type>Enhancement` | `PolicyEnhancement.gsx`  |
| Template file    | PascalCase + `.gst` | `InvoiceTemplate.gst`   |
| Test class       | `<Subject>Test`   | `PolicyCalculatorTest.gs`  |

---

## Query Performance — Most Critical Check

```gosu
// ❌ Dot navigation across entity boundaries — fires N queries
var coverages = policy.Lines*.Vehicles*.Coverages.toList()

// ✅ Single optimized query
var coverages = Query.make(Coverage)
    .compare("PolicyID", Equals, policy.ID)
    .select()
    .toList()

// ❌ Load everything into memory, then filter in Gosu
var allPolicies    = Query.make(Policy).select().toList()
var activePolicies = allPolicies.where(\ p -> p.Status == PolicyStatus.TC_INFORCE)

// ✅ Filter at the database level
var activePolicies = Query.make(Policy)
    .compare("Status", Equals, PolicyStatus.TC_INFORCE)
    .select()
    .toList()

// ❌ N+1: one query per element in a loop
for (policy in policies) {
  var vehicles = policy.Vehicles   // 1 query per iteration
}

// ✅ Batch load with arrays()
var allVehicles = policies.arrays("Vehicles")
```

**Flags:**
- Dot navigation deeper than one hop (`a.B.C`, `a.B*.C`)
- `.where()` applied to a full `Query.make(...).select()` result
- Property access inside a `for` loop that crosses an entity boundary
- Unbounded `*` array expansion without a constrained starting collection

## In-Memory Collection Performance

```gosu
// ❌ Two-pass: filter then count
if (items.where(\ i -> i.Active).Count > 0) { }

// ✅ Short-circuit on first match
if (items.hasMatch(\ i -> i.Active)) { }

// ❌ Full filter to get one element
var first = items.where(\ i -> i.Name == "Alice").first()

// ✅ Stop on first match
var first = items.firstWhere(\ i -> i.Name == "Alice")

// ❌ Sort entire list just to get min/max
var max = items.orderByDescending(\ i -> i.Amount).first()

// ✅ Use max() if available, or reduce
var max = items.map(\ i -> i.Amount).max()
```

---

## Type Safety

```gosu
// ❌ Unsafe cast — throws ClassCastException if wrong
var policy = obj as Policy

// ✅ Safe cast with null check
var policy = obj as? Policy
if (policy != null) { ... }

// ✅ Type check first
if (obj typeis Policy) {
  (obj as Policy).doSomething()
}

// ❌ Hardcoded TypeKey string
if (policy.Status == "inforce") { }

// ✅ TypeKey constant
if (policy.Status == PolicyStatus.TC_INFORCE) { }
```

---

## Guidewire-Specific

```gosu
// ❌ Entity creation outside a bundle
var policy = new Policy()
policy.PolicyNumber = "POL-001"

// ✅ Within a bundle
gw.transaction.Transaction.runWithNewBundle(\ bundle -> {
  var policy = bundle.add(new Policy())
  policy.PolicyNumber = "POL-001"
})

// ❌ Hardcoded display string
label.Value = "Policy Summary"

// ✅ DisplayKey
label.Value = displaykey.Web.Policy.Summary.Title
```

**Flags:**
- Entity construction/modification outside a bundle context
- Hardcoded TypeKey string literals
- User-visible hardcoded strings instead of DisplayKeys
- Accessing lazy-loaded associations outside a transaction
- Missing `@Export` on rule classes

---

## Review Output Format

```
## Gosu Code Review: [File / Feature]

### Critical
- [PolicyService.gs:42] Null chain `policy.Account.Address.City`
  → Use `policy?.Account?.Address?.City ?: ""`

### Important
- [PolicyUtils.gs:15] Static method `isHighRisk()` should be an enhancement property on `Policy`
- [ClaimService.gs:67] `.where(...).Count > 0` → use `.hasMatch(...)`
- [RuleClass.gs:12] Missing `@Export` annotation

### Code Smell
- [Helper.gs:8] Variable `_PolicyData` should be `_policyData`

### Good
- ✅ Consistent use of `?:` for null defaults throughout
- ✅ Blocks and lambdas used idiomatically
- ✅ TypeKey constants used everywhere
```

---

## Severity Levels

| Level | Meaning | Action |
|-------|---------|--------|
| **Critical** | NPE, data corruption, runtime error | Must fix before merge |
| **Important** | Performance, correctness, GW best practice | Should fix |
| **Code Smell** | Style, naming, idioms | Nice to have |
| **Good** | Reinforce positive patterns | Acknowledge |
