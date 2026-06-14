---
name: gosu-syntax
description: Gosu language syntax reference — types, null safety, lambdas, blocks, enhancements, properties, collections. Use when writing Gosu code, asking about language features, or converting Java patterns to Gosu idioms.
---

# Gosu Language Syntax Reference

## When to Use
- Writing Gosu classes, scripts, or enhancements
- "how do I write X in Gosu" / "Gosu syntax for X"
- Converting Java patterns to idiomatic Gosu
- Questions about operators, types, or language features

---

## Type System

### Primitive and Common Types

| Gosu         | Notes                              |
|--------------|------------------------------------|
| `String`     | Immutable, supports `${}` templates |
| `int` / `Integer` | Auto-boxed                    |
| `long` / `Long`   |                                |
| `double` / `Double` |                              |
| `boolean` / `Boolean` |                            |
| `Date`       | `java.util.Date`                   |
| `BigDecimal` | Preferred for monetary values      |
| `List<T>`    | `java.util.List`                   |
| `Map<K,V>`   | `java.util.Map`                    |

### Type Inference with `var`

```gosu
var name  = "Alice"             // String
var count = 42                  // int
var ratio = 3.14                // double
var items = {"a", "b", "c"}    // List<String>
var map   = {"k" -> 1}         // Map<String, Integer>
```

---

## Properties

```gosu
class Person {
  var _name  : String as Name           // read/write property
  var _age   : int    as readonly Age   // read-only property

  construct(name : String, age : int) {
    _name = name
    _age  = age
  }
}

// Usage
var p = new Person("Alice", 30)
p.Name = "Bob"       // setter
print(p.Age)         // getter
```

---

## Null Safety

```gosu
// ❌ NPE risk — unsafe chain
var city = user.Address.City.toUpperCase()

// ✅ Safe navigation (?.)
var city = user?.Address?.City?.toUpperCase()

// ✅ Elvis operator (?:) — default if null
var city = user?.Address?.City ?: "Unknown"

// ✅ Explicit null check
if (user.Address != null) {
  var city = user.Address.City
}
```

---

## String Templates

```gosu
var name    = "World"
var hello   = "Hello, ${name}!"
var calc    = "2 + 2 = ${2 + 2}"
var ternary = "Status: ${active ? "on" : "off"}"
var multi   = "Name: ${p.Name}, Age: ${p.Age}"
```

---

## Blocks (Lambdas)

Blocks are first-class objects in Gosu, equivalent to lambdas.

```gosu
// Block type: block(ParamType): ReturnType
var double : block(n : int) : int = \ n -> n * 2

// Inline in collection operations
var adults   = people.where(\  p -> p.Age >= 18)
var names    = people.map(\    p -> p.Name)
var total    = numbers.reduce(0, \ sum, n -> sum + n)

// Multi-line block
var filtered = items.where(\ item -> {
  var isActive = item.Status == "Active"
  return isActive and item.Amount > 0
})

// Block as function parameter
function apply(value : int, fn : block(n : int) : int) : int {
  return fn(value)
}
var result = apply(5, \ n -> n * n)   // 25
```

---

## Enhancements (Extension Methods)

Enhancements add methods/properties to existing types without subclassing.
File extension: `.gsx`.

```gosu
// StringEnhancement.gsx
enhancement StringEnhancement : String {

  function isPalindrome() : boolean {
    return this == new StringBuilder(this).reverse().toString()
  }

  property get WordCount() : int {
    return this.split(" ").length
  }
}

// Usage (no import needed if on classpath)
print("racecar".isPalindrome())   // true
print("hello world".WordCount)    // 2
```

---

## Named Arguments & Default Values

```gosu
function createPolicy(
    policyNumber : String,
    premium      : BigDecimal = BigDecimal.ZERO,
    active       : boolean    = true
) : Policy {
  // ...
}

// Positional
var p1 = createPolicy("POL-001")

// Named (any order, skip defaults)
var p2 = createPolicy(:policyNumber = "POL-002", :active = false)
```

---

## Ranges

```gosu
var inclusive  = 1..5      // 1, 2, 3, 4, 5
var exclusive  = 1..|5     // 1, 2, 3, 4

for (i in 0..4) {
  print(i)
}
```

---

## Delegation

Compose behavior from other objects using `delegate`.

```gosu
interface Auditable {
  function logChange(field : String)
}

class AuditImpl implements Auditable {
  override function logChange(field : String) { print("Changed: ${field}") }
}

class Policy implements Auditable {
  delegate _audit : Auditable = new AuditImpl()
  // logChange() is automatically delegated to _audit
}
```

---

## `typeis` and Safe Cast

```gosu
// Type check
if (obj typeis Policy) {
  print(obj.PolicyNumber)   // obj is auto-cast inside the block
}

// Safe cast (returns null if wrong type)
var policy = obj as? Policy
if (policy != null) {
  print(policy.PolicyNumber)
}

// Unsafe cast (throws ClassCastException if wrong)
var policy = obj as Policy
```

---

## Program Files (.gsp)

Scripts mix top-level statements, functions, and classes freely.

```gosu
// run.gsp
uses java.util.Date

print("Started: ${new Date()}")

function greet(name : String) : String {
  return "Hello, ${name}!"
}

print(greet("Gosu"))
```

---

## Common Idioms Quick Reference

```gosu
// Safe navigation with default
var val = obj?.Property ?: defaultValue

// Existence check (preferred over .where().Count > 0)
var exists = list.hasMatch(\ x -> x.Active)

// First match (null if none)
var first = list.firstWhere(\ x -> x.Name == "Alice")

// Count matching
var count = list.countWhere(\ x -> x.Active)

// Transform pipeline
var result = items
    .where(\  i -> i.isValid())
    .map(\    i -> i.toDTO())
    .toList()
```

See [collections.md](references/collections.md) for the full collection API reference.
