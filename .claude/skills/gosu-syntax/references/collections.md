# Gosu Collections Reference

## List Operations

```gosu
var list : List<String> = {"apple", "banana", "cherry"}

// --- Filtering ---
list.where(\          s -> s.startsWith("a"))      // List<String>
list.firstWhere(\     s -> s.length() > 5)         // String? (null if none)
list.lastWhere(\      s -> s.contains("a"))        // String? (null if none)
list.hasMatch(\       s -> s == "banana")          // boolean
list.countWhere(\     s -> s.length() == 6)        // int

// --- Transformation ---
list.map(\    s -> s.toUpperCase())                // List<String>
list.flatMap(\ s -> s.toCharArray() as List)       // flattened

// --- Sorting ---
list.orderBy(\           s -> s)                   // ascending by value
list.orderByDescending(\ s -> s.length())          // descending by length

// --- Aggregation ---
list.reduce("", \ acc, s -> acc + s)               // fold left
list.join(", ")                                    // "apple, banana, cherry"
list.sum(\    s -> s.length())                     // sum of lengths (int)
list.min(\    s -> s.length())                     // element with min length
list.max(\    s -> s.length())                     // element with max length

// --- Inspection ---
list.isEmpty()                                     // boolean
list.Count                                         // int (property)
list.first()                                       // first (throws if empty)
list.last()                                        // last (throws if empty)
list.single()                                      // only element (throws if ≠ 1)
list.contains("apple")                             // boolean

// --- Conversion ---
list.toTypedArray()                                // String[]
list.toSet()                                       // Set<String>
```

## Map Operations

```gosu
var map : Map<String, Integer> = {"a" -> 1, "b" -> 2, "c" -> 3}

map.Keys                                           // Set<String>
map.Values                                         // Collection<Integer>
map.eachKeyAndValue(\ k, v -> print("${k}=${v}"))
map.mapValues(\ v -> v * 2)                        // Map<String, Integer>
map.containsKey("a")                               // boolean

// Safe access
var val  = map.get("a")          // Integer? (null if absent)
var safe = map.get("x") ?: 0    // with default
```

## Partition

Split a list into matched / unmatched.

```gosu
var partition = people.partition(\ p -> p.Age >= 18)
var adults    = partition.Matched    // List<Person>
var minors    = partition.Unmatched  // List<Person>
```

## Arrays

```gosu
var arr : String[] = {"x", "y", "z"}
var len  = arr.length
var el   = arr[0]

// Convert
var list = arr.toList()
var back = list.toTypedArray()
```

## Common Pipeline Pattern

```gosu
var result = rawItems
    .where(\  i -> i.isActive())
    .map(\    i -> i.toDTO())
    .orderBy(\ dto -> dto.Name)
    .toList()
```
