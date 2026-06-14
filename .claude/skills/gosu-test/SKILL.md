---
name: gosu-test
description: Gosu unit testing with GUnit — test structure, assertions, naming conventions, enhancement and rule testing, and test data builder patterns. Use when writing or reviewing tests for Gosu code.
---

# Gosu Testing with GUnit

## When to Use
- "write a test for this Gosu class / enhancement / rule"
- "how to test Gosu code"
- "GUnit patterns" / "test structure"
- Reviewing test coverage for Guidewire customizations

---

## Basic Test Structure

```gosu
uses gw.testharness.GWUnitTestBase

class PolicyCalculatorTest extends GWUnitTestBase {

  function testCalculatePremium_StandardRisk_ReturnsBasePremium() {
    // Arrange
    var calc   = new PolicyCalculator()
    var policy = TestDataBuilder.buildPolicy(:riskScore = 50)

    // Act
    var premium = calc.calculatePremium(policy)

    // Assert
    assertEquals("Standard risk premium mismatch",
        new BigDecimal("1200.00"), premium)
  }

  function testCalculatePremium_HighRisk_AppliesSurcharge() {
    var calc    = new PolicyCalculator()
    var policy  = TestDataBuilder.buildPolicy(:riskScore = 90)

    var premium = calc.calculatePremium(policy)

    assertTrue("Surcharge not applied", premium > new BigDecimal("1200.00"))
  }

  function testCalculatePremium_NullPolicy_ThrowsException() {
    var calc = new PolicyCalculator()
    try {
      calc.calculatePremium(null)
      fail("Expected IllegalArgumentException")
    } catch (e : IllegalArgumentException) {
      // expected
    }
  }
}
```

---

## Common Assertions

```gosu
assertEquals(expected, actual)
assertEquals("message", expected, actual)
assertNotNull(value)
assertNotNull("message", value)
assertNull(value)
assertTrue(condition)
assertTrue("message", condition)
assertFalse(condition)
assertFalse("message", condition)

// Gosu collection helpers
assertContains(collection, element)
assertNotContains(collection, element)
```

---

## Testing Enhancements

```gosu
class PolicyEnhancementTest extends GWUnitTestBase {

  function testTotalPremium_SumsAllLines() {
    var policy = TestDataBuilder.buildPolicyWithLines(
        {500.00bd, 300.00bd, 400.00bd}
    )

    assertEquals(new BigDecimal("1200.00"), policy.TotalPremium)
  }

  function testIsEligibleForDiscount_WithManyPriorPolicies_ReturnsTrue() {
    var policy = TestDataBuilder.buildPolicy(:priorPoliciesCount = 5)

    assertTrue(policy.IsEligibleForDiscount)
  }

  function testIsEligibleForDiscount_NewCustomer_ReturnsFalse() {
    var policy = TestDataBuilder.buildPolicy(:priorPoliciesCount = 0)

    assertFalse(policy.IsEligibleForDiscount)
  }
}
```

---

## Testing Validation Rules

```gosu
class ValidationRule_PolicyEffectiveDateTest extends GWUnitTestBase {

  function testEffectiveDateInPast_ReturnsError() {
    var rule   = new ValidationRule_PolicyEffectiveDate()
    var period = TestDataBuilder.buildPeriod()
    period.EditEffectiveDate = Date.Today.addDays(-1)

    var result = rule.validateEffectiveDate(period)

    assertNotNull("Expected a validation error", result)
    assertEquals(ValidationLevel.TC_ERROR, result.Level)
  }

  function testEffectiveDateToday_ReturnsNull() {
    var rule   = new ValidationRule_PolicyEffectiveDate()
    var period = TestDataBuilder.buildPeriod()
    period.EditEffectiveDate = Date.Today

    var result = rule.validateEffectiveDate(period)

    assertNull("Today's date should be valid", result)
  }

  function testEffectiveDateFuture_ReturnsNull() {
    var rule   = new ValidationRule_PolicyEffectiveDate()
    var period = TestDataBuilder.buildPeriod()
    period.EditEffectiveDate = Date.Today.addDays(30)

    assertNull(rule.validateEffectiveDate(period))
  }
}
```

---

## Testing Underwriting Rules

```gosu
class UWRule_HighValuePropertyTest extends GWUnitTestBase {

  function testHighValueDwelling_BlocksIssuance() {
    var rule   = new UWRule_HighValueProperty()
    var period = TestDataBuilder.buildPeriodWithDwelling(
        :replacementCost = 3_000_000bd
    )

    var issues = rule.evaluate(period)

    assertEquals(1, issues.length)
    assertEquals(UWIssueSeverity.TC_BLOCKSISSUANCE, issues[0].Severity)
  }

  function testStandardValueDwelling_NoIssues() {
    var rule   = new UWRule_HighValueProperty()
    var period = TestDataBuilder.buildPeriodWithDwelling(
        :replacementCost = 500_000bd
    )

    var issues = rule.evaluate(period)

    assertEquals(0, issues.length)
  }
}
```

---

## Test Data Builder Pattern

Centralizes entity construction for tests — keeps test methods focused on behavior.

```gosu
// TestDataBuilder.gs
class TestDataBuilder {

  static function buildPolicy(
      riskScore          : int = 50,
      priorPoliciesCount : int = 0
  ) : Policy {
    // Build a minimal in-memory Policy for unit testing
    // (adapt to your test framework's entity creation mechanism)
    var policy = new Policy_Ext()
    policy.RiskScore = riskScore
    // ... set other defaults
    return policy
  }

  static function buildPeriod() : PolicyPeriod {
    var period = new PolicyPeriod()
    period.EditEffectiveDate = Date.Today
    return period
  }
}
```

---

## Test Naming Convention

Pattern: `test<MethodOrBehavior>_<Condition>_<ExpectedOutcome>`

```gosu
// ✅ Descriptive — condition and outcome are clear
function testCalculatePremium_ZeroCoverages_ReturnsZero()
function testIsHighRisk_WithPriorClaims_ReturnsTrue()
function testApplyDiscount_PolicyInactive_ThrowsException()
function testValidateEffectiveDate_DateInPast_ReturnsError()

// ❌ Vague — tells you nothing about what's being tested
function testCalculate()
function test1()
function testValidation()
```

---

## Recommended Test Layout

```
tests/
└── gosu/
    ├── calculation/
    │   └── PolicyCalculatorTest.gs
    ├── enhancement/
    │   ├── PolicyEnhancementTest.gs
    │   └── ClaimEnhancementTest.gs
    ├── rules/
    │   ├── ValidationRule_PolicyEffectiveDateTest.gs
    │   └── UWRule_HighValuePropertyTest.gs
    └── util/
        └── TestDataBuilder.gs
```

---

## Tips

- One logical assertion per test function when possible
- Tests should be independent — no shared mutable state between tests
- Use `TestDataBuilder` for complex entity setup; keep test bodies short
- Test only **your** business logic, not Guidewire framework behavior
- Name test files with the `Test` suffix: `PolicyCalculatorTest.gs`
