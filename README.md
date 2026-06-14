# Gosu Claude Skills

Claude Code skills and agents for **Gosu** developers working with **Guidewire InsuranceSuite**.

This project provides Claude with deep knowledge of the Gosu programming language and Guidewire platform patterns, so it can assist with code generation, review, and architecture decisions in your insurance software projects.

---

## What's Included

### Skills

| Skill | Trigger | Description |
|-------|---------|-------------|
| `gosu-best-practices` | *(always active)* | Gosu-specific best practices applied automatically — Query.make(), arrays(), null safety, blocks, enhancements, bundle management, anti-patterns |
| `gosu-syntax` | writing Gosu, language questions | Types, null safety, lambdas, enhancements, properties, collections |
| `gosu-guidewire` | PCF, rules, entities, TypeKey | Guidewire-specific patterns for PolicyCenter / ClaimCenter / BillingCenter |
| `gosu-code-review` | "review Gosu", "check code", "refactor" | Code review checklist: null safety, idioms, naming, performance, GW best practices |
| `gosu-xsd-types` | XML, XSD, SOAP, JSON, web services | XSD types as native objects, XML parsing, SOAP stubs, JSON |
| `gosu-test` | "write a test", GUnit, test patterns | GUnit test structure, assertions, rule/enhancement testing, TestDataBuilder |

### Agents

| Agent | Description |
|-------|-------------|
| `gosu-reviewer` | Deep Gosu code review with confidence scoring — identifies NPE risks, non-idiomatic code, Guidewire violations |
| `gosu-guidewire-expert` | Guidewire architecture advice — entity modeling, PCF design, rule engine, bundle management, upgrades |

---

## Installation

Copy the `.claude` folder into the root of your Gosu/Guidewire project:

```bash
# Clone this repo
git clone https://github.com/<your-org>/gosu-claude-skills.git

# Copy skills and agents into your project
cp -r gosu-claude-skills/.claude/skills   your-project/.claude/
cp -r gosu-claude-skills/.claude/agents   your-project/.claude/
```

Or use it as a git submodule:

```bash
cd your-project
git submodule add https://github.com/<your-org>/gosu-claude-skills.git .gosu-claude
cp -r .gosu-claude/.claude/skills  .claude/
cp -r .gosu-claude/.claude/agents  .claude/
```

After copying, Claude Code will automatically load the skills and agents when you open your project.

---

## Usage Examples

### Ask about Gosu syntax

```
How do I filter a list and get the first match in Gosu?
```

Claude will apply the `gosu-syntax` skill and give idiomatic Gosu answers.

---

### Review Gosu code

```
/gosu-code-review
```

or

```
Review the file PolicyEnhancement.gsx for Gosu best practices
```

---

### Get Guidewire architecture advice

```
What's the right way to add a computed property to the Policy entity in PolicyCenter?
```

The `gosu-guidewire` skill and `gosu-guidewire-expert` agent will guide you toward enhancement-based patterns.

---

### Deep code review with the agent

```
Use the gosu-reviewer agent to review all .gs files in src/rules/
```

---

### Write tests

```
Write GUnit tests for the PolicyCalculator class
```

---

## File Structure

```
.claude/
├── skills/
│   ├── gosu-best-practices/
│   │   └── SKILL.md                    # Always-active best practices (background knowledge)
│   ├── gosu-syntax/
│   │   ├── SKILL.md                    # Language syntax reference
│   │   └── references/
│   │       └── collections.md          # Full collection API
│   ├── gosu-guidewire/
│   │   ├── SKILL.md                    # Guidewire patterns
│   │   └── references/
│   │       ├── pcf.md                  # PCF patterns
│   │       ├── rules.md                # Rule engine patterns
│   │       └── entities.md             # Entity query and navigation
│   ├── gosu-code-review/
│   │   └── SKILL.md                    # Review checklist
│   ├── gosu-xsd-types/
│   │   └── SKILL.md                    # XML/XSD/SOAP/JSON
│   └── gosu-test/
│       └── SKILL.md                    # GUnit testing
└── agents/
    ├── gosu-reviewer.md                # Code review agent
    └── gosu-guidewire-expert.md        # Architecture expert agent
```

---

## Requirements

- [Claude Code](https://claude.ai/code) CLI or IDE extension
- A Guidewire InsuranceSuite project using Gosu (or standalone Gosu project)

---

## Contributing

Contributions are welcome. Areas where help is most useful:

- More Guidewire product-specific patterns (BillingCenter, ClaimCenter deep dives)
- Integration patterns (REST APIs, messaging, Cloud API)
- ProductModel configuration examples
- Additional test patterns and test utilities

Please open an issue or pull request.

---

## Resources

- [Gosu Language Site](https://gosu-lang.github.io/)
- [Guidewire Developer Hub](https://www.guidewire.com/developers/developer-tools-and-guides/gosu-programming-language)
- [Gosu Quickstart](https://gosu-lang.github.io/quickstart.html)
- [Gosu Grammar](https://gosu-lang.github.io/grammar.html)

---

## License

MIT
