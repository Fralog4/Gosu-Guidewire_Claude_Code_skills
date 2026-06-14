# Guidewire Entity Patterns

---

## Entity Basics

Guidewire entities are defined in `.eti` / `.etx` files and compiled into Gosu classes.
You never instantiate entities directly outside a bundle.

```gosu
// ✅ Always create within a bundle
gw.transaction.Transaction.runWithNewBundle(\ bundle -> {
  var note = bundle.add(new Note())
  note.Body   = "Created by rule"
  note.Author = User.util.CurrentUser
})

// ✅ Load an existing entity into a bundle for modification
gw.transaction.Transaction.runWithNewBundle(\ bundle -> {
  var policy = bundle.load(Policy, policyPublicId)
  policy.ReviewFlag = true
})
```

---

## Entity Querying

```gosu
uses gw.api.database.Query
uses gw.api.database.Restriction

// Single result by public ID
var policy = Query.make(Policy)
    .compare("PublicID", Equals, "pc:1")
    .select()
    .first()

// Multiple results
var openClaims = Query.make(Claim)
    .compare("State", Equals, ClaimState.TC_OPEN)
    .select()
    .toList()

// Compound criteria
var results = Query.make(Activity)
    .compare("AssignedUser", Equals, currentUser)
    .compare("Status",       Equals, ActivityStatus.TC_OPEN)
    .compare("Priority",     Equals, Priority.TC_HIGH)
    .select()
    .toList()

// Null-safe: handle empty result
var policy = Query.make(Policy)
    .compare("PolicyNumber", Equals, policyNumber)
    .select()
    .first()
if (policy == null) {
  throw new DisplayableException(displaykey.Web.Policy.NotFound(policyNumber))
}
```

---

## Accessing Related Entities

Related entities (associations) are lazy-loaded — always access them inside a transaction.

```gosu
// ✅ Inside a bundle / transaction context
var contacts = policy.Account.AccountContacts   // safe

// Null-safe navigation for optional associations
var city = policy?.Account?.PrimaryAddress?.City ?: ""

// Iterate related entities safely
for (line in period.Lines) {
  print(line.PatternCode)
}
```

---

## Checking Field Changes (Pre-Update)

```gosu
// Inside a pre-update rule or bundle context
if (entity.isFieldChanged("Status")) {
  var oldStatus = entity.getOriginalValue("Status") as typekey.PolicyStatus
  var newStatus = entity.Status
  print("Changed from ${oldStatus.Code} to ${newStatus.Code}")
}
```

---

## Soft-Delete Pattern

Guidewire entities are rarely hard-deleted. Use status flags instead.

```gosu
// ✅ Soft delete via status
gw.transaction.Transaction.runWithNewBundle(\ bundle -> {
  var record = bundle.load(MyEntity, recordId)
  record.Status = MyEntityStatus.TC_INACTIVE
})

// ❌ Avoid hard delete unless explicitly required
bundle.delete(record)
```

---

## Common Entity Relationships

```
Account
  └─ Policy (1..*)
       └─ PolicyPeriod (1..*)
            ├─ Line (1..*) — e.g. HomeownersLine, CommercialPackageLine
            │    └─ Coverage (1..*)
            └─ PolicyContact (0..*)

Claim
  ├─ Exposure (1..*)
  │    └─ Reserve (0..*)
  ├─ Activity (0..*)
  └─ Note (0..*)
```

---

## Extension Fields

Custom fields added to entities via `.etx` files are accessed the same as built-in fields.

```gosu
// Assuming a custom field MyCustomField_Ext on Policy
policy.MyCustomField_Ext = "custom value"
print(policy.MyCustomField_Ext)
```

Convention: suffix custom fields with `_Ext` to distinguish from platform fields.
