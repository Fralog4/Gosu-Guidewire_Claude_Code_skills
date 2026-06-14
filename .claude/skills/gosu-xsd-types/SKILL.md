---
name: gosu-xsd-types
description: Gosu XSD/XML integration — XSD-generated types as native objects, XML parsing/building, SOAP web service stubs, JSON support, and TypeKey-to-string mapping. Use when working with external schemas, XML-based integrations, or web services.
---

# Gosu XSD and XML Integration

## When to Use
- Working with `.xsd` schema files in Gosu
- Parsing or producing XML
- Consuming SOAP web services from WSDL
- Working with JSON in Gosu
- "how do I read XML / call a web service in Gosu"

---

## XSD Types as Native Gosu Objects

Gosu's Open Type System treats XSD-defined types as first-class objects.
No manual parsing or casting required.

```gosu
// Given: policy.xsd defines <Policy> with <PolicyNumber> and <EffDate>
uses xsd.policy.Policy

// Build
var req = new Policy()
req.PolicyNumber = "POL-001"
req.EffDate      = Date.Today

// Serialize to XML string
var xmlOut = req.asUTFString()

// Deserialize from XML string
var parsed = Policy.parse(xmlString)
print(parsed.PolicyNumber)   // "POL-001"
```

**Key benefit**: type-safe access — no XPath strings, no manual element lookup.

---

## XML Parsing and Building (Low-Level)

Use when you need to work with arbitrary XML without a schema.

```gosu
uses gw.xml.XmlElement

// Parse
var root  = XmlElement.parse(xmlString)
var value = root.getChild("FieldName").Text

// Navigate nested elements
var city = root.getChild("Address")?.getChild("City")?.Text ?: ""

// Build
var el = new XmlElement("Request")
el.addChild("PolicyNumber").Text = "POL-001"
el.addChild("Status").Text       = "active"
var output = el.asUTFString()
```

---

## Namespace-Aware XML

```gosu
uses gw.xml.XmlElement
uses javax.xml.namespace.QName

var ns  = "http://www.example.com/schema/v1"
var doc = new XmlElement(new QName(ns, "PolicyRequest"))
doc.setAttributeValue("version", "1.0")

var numEl = doc.addChild(new QName(ns, "PolicyNumber"))
numEl.Text = "POL-001"

print(doc.asUTFString())
```

---

## SOAP Web Services

Gosu generates type-safe stub classes from WSDL files at build time.

```gosu
// Given: ExternalRatingService.wsdl → generates ExternalRatingService_PortType
uses services.rating.ExternalRatingService_PortType
uses services.rating.RatingRequest
uses services.rating.RatingResponse

// Create stub (URL from config or parameter)
var port = ExternalRatingService_PortType_Stub.create(serviceUrl)

// Build request using generated XSD type
var request = new RatingRequest()
request.PolicyNumber = "POL-001"
request.CoverageType = "HO3"

// Call
var response : RatingResponse = port.calculateRating(request)
print(response.Premium)
```

---

## JSON Support

```gosu
uses gw.lang.reflect.json.JSONObject
uses gw.lang.reflect.json.JSONArray

// Parse JSON object
var obj  = JSONObject.parse('{"name":"Alice","score":42}')
var name = obj["name"]  as String
var score = obj["score"] as Integer

// Build JSON object
var out = new JSONObject()
out["policyNumber"] = "POL-001"
out["active"]       = true
out["premium"]      = 1200.00
print(out.toJSONString())

// Parse JSON array
var arr   = JSONArray.parse('[{"id":1},{"id":2}]')
var first = arr[0] as JSONObject
print(first["id"])
```

---

## TypeKey ↔ String Mapping

Useful when integrating with external systems that send TypeKey codes as strings.

```gosu
// String → TypeKey (safe lookup, returns null if not found)
var statusKey = typekey.PolicyStatus.get(xmlStatusString)
if (statusKey != null) {
  policy.Status = statusKey
} else {
  throw new IllegalArgumentException("Unknown status: ${xmlStatusString}")
}

// TypeKey → String (for sending to external system)
var code        = policy.Status.Code          // e.g. "inforce"
var displayName = policy.Status.DisplayName   // e.g. "In Force"
```

---

## Common Patterns

### Null-safe XML navigation
```gosu
var city = root.getChild("Address")
              ?.getChild("City")
              ?.Text
            ?: "Unknown"
```

### Iterate XML child elements
```gosu
for (lineEl in root.getChildren("CoverageLine")) {
  var code   = lineEl.getChild("Code").Text
  var amount = new BigDecimal(lineEl.getChild("Amount").Text)
  print("${code}: ${amount}")
}
```

### Validate before parsing
```gosu
if (xmlString == null or xmlString.trim().isEmpty()) {
  throw new IllegalArgumentException("Empty XML payload")
}
var root = XmlElement.parse(xmlString)
```
