---
name: gosu-best-practices
description: Gosu-specific best practices — Query.make() over dot navigation, batch loading with arrays(), filter at DB level, blocks as true closures, enhancements, bundle management, null safety, and anti-patterns Java developers bring into Gosu. Apply when writing, reviewing, or advising on Gosu code.
user-invocable: false
---

# Gosu Best Practices

These are **Gosu-specific** best practices. Many differ significantly from Java idioms.
Apply them automatically when writing, reviewing, or advising on Gosu code.

---

## 1. Query.make() Over Dot Navigation — CRITICAL

The single most important performance rule in Gosu/Guidewire.

**Why**: Every property access that crosses an entity boundary (dot notation) executes a separate database query. Chaining them — especially inside loops or with the `*` array expansion operator — causes catastrophic N+1 problems.

```gosu
// ❌ ANTI-PATTERN: dot navigation — triggers 531 queries for 500 vehicles
var coverages = policy.Lines*.Vehicles*.Coverages.toList()

// ✅ CORRECT: Query.make() — 1 optimized query
var coverages = Query.make(Coverage)
    .compare("PolicyID", Equals, policy.ID)
    .select()
    .toList()
```

**Rule**: If you are more than one entity hop away from your starting point, use `Query.make()`.

Direct navigation is acceptable **only** for:
- Accessing a single, directly related entity (one hop, no loop)
- Properties on the entity itself (not crossing a relationship boundary)

---

## 2. arrays() for Batch Loading — Avoid N+1 on Collections

When you need to traverse a one-to-many relationship across a collection, use `arrays()` instead of iterating.

**Why**: Dot notation inside a loop fires one query per iteration. `arrays()` batches the entire load into a minimal number of queries.

```gosu
// ❌ N+1: fires one query per policy (1000 policies = 1001 queries)
for (policy in policies) {
  var vehicles = policy.Vehicles   // 1 query per iteration
}

// ✅ Batch load: 3 queries total regardless of collection size
var allVehicles = policies.arrays("Vehicles")

// ✅ Multi-level batch load
var allCoverages = policies.arrays("Lines.Vehicles.Coverages")
```

**When to use `arrays()`**: Any time you iterate a collection and access a related entity property in the loop body.

---

## 3. Filter at the Database Level — Never Load Then Filter

**Why**: Loading all entities into Gosu memory and filtering in code wastes memory, network bandwidth, and database resources. Let the database do the filtering.

```gosu
// ❌ Loads ALL policies into memory (could be millions of rows)
var allPolicies   = Query.make(Policy).select().toList()
var activePolicies = allPolicies.where(\ p -> p.Status == PolicyStatus.TC_INFORCE)

// ✅ The database returns only what you need
var activePolicies = Query.make(Policy)
    .compare("Status", Equals, PolicyStatus.TC_INFORCE)
    .select()
    .toList()

// ✅ Multiple conditions in the query
var openHighPriority = Query.make(Activity)
    .compare("Status",   Equals, ActivityStatus.TC_OPEN)
    .compare("Priority", Equals, Priority.TC_HIGH)
    .compare("AssignedUser", Equals, User.util.CurrentUser)
    .select()
    .toList()
```

**Rule**: `.where()` on a loaded collection is valid for in-memory filtering of small, already-loaded datasets. For anything that comes from the database, put conditions in the `Query`.

---

## 4. Avoid Unbounded Array Expansion (`*`)

The `*` operator on entity arrays expands every element. Without constraints, this loads entire tables.

```gosu
// ❌ Loads every Vehicle for every Policy in the system
var allVehicles = Policy*.Vehicles

// ❌ Worse: loads a cartesian explosion of data
var allCoverages = Policy*.Lines*.Vehicles*.Coverages

// ✅ Start from a constrained set
var openPolicies = Query.make(Policy)
    .compare("Status", Equals, PolicyStatus.TC_INFORCE)
    .select()
    .toList()
var vehicles = openPolicies.arrays("Vehicles")
```

**Rule**: `*` is only safe when the left-hand collection is already small and well-bounded.

---

## 5. Null Safety — Gosu Operators, Not Null Checks

Gosu provides built-in operators that make null handling concise and expressive.

```gosu
// ❌ Java-style explicit null checks — verbose
String city = null
if (policy != null && policy.Account != null
    && policy.Account.PrimaryAddress != null) {
  city = policy.Account.PrimaryAddress.City
}
if (city == null) city = "Unknown"

// ✅ Gosu idiom — safe navigation + Elvis
var city = policy?.Account?.PrimaryAddress?.City ?: "Unknown"

// ✅ Safe call on potentially-null result
var firstOpen = claims.firstWhere(\ c -> c.State == ClaimState.TC_OPEN)
var claimNum  = firstOpen?.ClaimNumber ?: "N/A"
```

**Operators**:
| Operator | Meaning |
|----------|---------|
| `?.` | Call method/property only if not null; returns null otherwise |
| `?:` | Return left side if not null; otherwise return right side (Elvis) |
| `as?` | Safe cast; returns null instead of throwing if wrong type |

---

## 6. Blocks Are True Closures — Not Java Lambdas

Gosu blocks capture variables **by reference**, not by value. They are not subject to the Java "effectively final" restriction.

```gosu
// ✅ Gosu blocks can close over and modify local variables
var counter = 0
var items   = {"a", "b", "c"}
items.each(\ s -> {
  counter++         // Allowed in Gosu — not allowed in Java lambdas
  print("${counter}: ${s}")
})

// ✅ Block type syntax
var transform : block(s : String) : String = \ s -> s.toUpperCase()

// ✅ Block with implicit single-expression return
var doubled = numbers.map(\ n -> n * 2)   // no return keyword needed
```

**Anti-patterns from Java devs**:

```gosu
// ❌ Java-style anonymous inner class — never do this in Gosu
var sorted = new Comparator<String>() {
  override function compare(a : String, b : String) : int { return a.compareTo(b) }
}

// ✅ Gosu block
var sorted = items.orderBy(\ s -> s)
```

---

## 7. Properties Over Getter/Setter Methods

Gosu properties are the idiomatic way to expose fields. Do not write Java-style `getX()` / `setX()` methods.

```gosu
// ❌ Java style
function getName() : String    { return _name }
function setName(n : String)   { _name = n }
function getAge() : int        { return _age }

// ✅ Gosu style — using 'as' for simple fields
var _name : String as Name
var _age  : int    as readonly Age

// ✅ Custom logic with property get/set
property get FullName() : String {
  return "${_firstName} ${_lastName}"
}
property set FullName(name : String) {
  var parts  = name.split(" ")
  _firstName = parts[0]
  _lastName  = parts[1]
}
```

**Access**:
```gosu
person.Name = "Alice"    // setter
print(person.Age)        // getter
print(person.FullName)   // computed property
```

---

## 8. Enhancements Over Static Utility Classes

Static utility classes are a Java pattern. Gosu has enhancements (`.gsx` files) that add methods directly to existing types — no imports required at the call site.

```gosu
// ❌ Java-style utility class
class PolicyUtils {
  static function getTotalPremium(policy : Policy) : BigDecimal { ... }
  static function isHighRisk(policy : Policy) : boolean { ... }
}
// Usage: PolicyUtils.isHighRisk(policy)

// ✅ Gosu enhancement — methods live on the type itself
// PolicyEnhancement.gsx
enhancement PolicyEnhancement : entity.Policy {
  property get TotalPremium() : BigDecimal {
    return this.Lines.sum(\ l -> l.TotalCostRPT.Amount)
  }
  property get IsHighRisk() : boolean { ... }
}
// Usage: policy.IsHighRisk — reads as natural language
```

**Important limitations of enhancements**:
- Statically dispatched — cannot be overridden or used polymorphically
- Cannot implement interfaces
- When polymorphism is needed, use composition with `delegate` instead

---

## 9. Bundle Management — Understand Read vs Write

Bundles are transaction boundaries. Mixing read and write incorrectly is a common source of bugs.

```gosu
// ✅ Writable bundle for modifications
gw.transaction.Transaction.runWithNewBundle(\ bundle -> {
  var policy = bundle.load(Policy, policyId)
  policy.ReviewFlag = true
  // bundle commits automatically on exit
})

// ✅ Read-only bundle when you only need to read
gw.transaction.Transaction.runWithNewReadOnlyBundle(\ bundle -> {
  var policy = bundle.load(Policy, policyId)
  print(policy.PolicyNumber)   // only reading
})

// ❌ Modifying entity outside any bundle
policy.ReviewFlag = true   // throws — no active bundle

// ❌ Trying to modify an entity from a read-only bundle
// Entities from read-only bundles cannot be modified; copy to writable bundle first
```

**Rule**: One logical operation = one bundle. Do not share bundles across separate business operations.

---

## 10. TypeKey Constants — Never String Literals

TypeKeys are strongly typed. String literals are not validated at compile time and break silently.

```gosu
// ❌ String literal — not type-safe, fails silently if typo
if (policy.Status == "inForce") { ... }   // typo — never matches

// ✅ TypeKey constant — validated at compile time
if (policy.Status == PolicyStatus.TC_INFORCE) { ... }

// ✅ Safe lookup from external string (e.g. XML, API payload)
var key = typekey.PolicyStatus.get(externalString)
if (key == null) {
  throw new IllegalArgumentException("Invalid status: ${externalString}")
}
policy.Status = key
```

---

## 11. Type Inference — Use `var`, Avoid Redundant Annotations

Gosu infers types in most contexts. Explicit type declarations add noise without benefit when the type is obvious from context.

```gosu
// ❌ Redundant — type is obvious from the right-hand side
var name    : String         = "Alice"
var count   : int            = 42
var items   : List<String>   = {"a", "b", "c"}

// ✅ Let the compiler infer it
var name  = "Alice"
var count = 42
var items = {"a", "b", "c"}

// ✅ Explicit annotation is appropriate when:
//    - initializing to null (type cannot be inferred)
//    - the inferred type is too wide (Object) and you want a narrower type
var policy  : Policy  = null
var service : IMyService = new MyServiceImpl()
```

---

## 12. `using` for Resource Management

Gosu's `using` statement is the idiomatic replacement for `try/finally` resource cleanup.

```gosu
// ❌ Java-style try/finally
var lock = getLock()
lock.lock()
try {
  doWork()
} finally {
  lock.unlock()
}

// ✅ Gosu using — automatically calls close/unlock/dispose
using (var lock = getLock()) {
  doWork()
}

using (var stream = new FileInputStream(file)) {
  readData(stream)
}
```

Works with any type that implements `Closeable`, `Lock`, `IReentrant`, or `IDisposable`.

---

## 13. Delegation Over Inheritance

When behavior composition is needed, prefer `delegate` over class inheritance.

```gosu
interface Printable {
  function print()
}

class ConsolePrinter implements Printable {
  override function print() { java.lang.System.out.println("output") }
}

// ✅ Compose via delegate — no tight coupling to ConsolePrinter
class Report implements Printable {
  delegate _printer : Printable = new ConsolePrinter()
  // print() is automatically delegated — no boilerplate
}
```

---

## 14. Named Arguments for Multi-Parameter Methods

Use named arguments to make call sites self-documenting, especially when multiple parameters have the same type.

```gosu
// ❌ Ambiguous — which Boolean is which?
createPolicy("POL-001", true, false, true)

// ✅ Named arguments — intent is clear
createPolicy(
    :policyNumber = "POL-001",
    :isActive     = true,
    :isRenewal    = false,
    :requiresUW   = true
)
```

---

## Quick Reference: Gosu vs Java Idiom Map

| Java Idiom | Gosu Equivalent |
|------------|----------------|
| `getX()` / `setX()` | Property `as X` |
| Static utility class | Enhancement `.gsx` |
| `implements` for composition | `delegate` |
| Anonymous inner class | Block `\ param -> expr` |
| `try/finally` for resources | `using (var x = ...)` |
| Null guard chains | `?.` and `?:` |
| Load all + filter in code | `Query.make().compare().select()` |
| Loop + collect | `.map()`, `.where()`, `.reduce()` |
| Explicit type everywhere | `var` with inference |
| String constants for enums | `typekey.X.TC_Y` |

---

## Anti-Pattern Summary

| Anti-Pattern | Why It's Wrong | Fix |
|-------------|----------------|-----|
| `a.B.C.D` deep chain | N queries, NPE risk | `Query.make()` + `?.` |
| `collection*.Relation` unbound | Can load entire table | `collection.arrays("Relation")` |
| Load all, filter with `.where()` | Loads millions of rows | Put conditions in `Query` |
| `if (x == "typekey_code")` | Not type-safe | `x == TypeList.TC_CODE` |
| Static `UtilClass.method(entity)` | Java smell | Enhancement method on entity |
| `getX()` / `setX()` methods | Java smell | `var _x as X` property |
| Modifying entity outside bundle | Runtime exception | Wrap in `runWithNewBundle` |
| Lambda closing over non-final vars | Doesn't apply in Gosu | Blocks capture by reference — it just works |
