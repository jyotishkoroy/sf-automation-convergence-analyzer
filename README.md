# Automation Convergence Analyzer (Fixed-Point Checker)

A Salesforce admin/QA tool that evaluates whether **record-triggered automation converges** to a stable final state (**fixed point**) or whether it can **oscillate** (A changes B, B changes A …).

> Public credit: **Jyotishko Roy** — https://orcid.org/0009-0000-2837-4731

## Why this exists

Most automation tooling is either:
- **linting** (style, best practices), or
- **logging** (what happened)

This project is closer to a **model checker**:
- builds a lightweight **effect model** (reads/writes) across **Flow + Apex Triggers**
- detects **cycles** in the dependency graph
- outputs a **cycle path** plus **minimal reproducer suggestions**

## What it analyzes

For a selected sObject (e.g., `Account`):

- Active **record-triggered flows** (via Tooling API)
- Active **Apex triggers** on that object (via Tooling API)

For each automation unit, it estimates:
- **read-set**: fields referenced in logic / entry criteria (heuristic)
- **write-set**: fields assigned/updated by the unit (heuristic)

Then it builds a dependency graph `A -> B` if **A writes something B reads**.

## Output classification

- **Convergent (static proof)**: dependency graph is acyclic → no oscillation possible under this model
- **Potential oscillation**: at least one cycle exists → may oscillate depending on runtime logic
- **Higher risk**: cycles that include mutual writes on the same field(s) (strong signal)

> These are conservative results. See `docs/limitations.md`.

## Quick start

### Deploy

```bash
sfdx force:source:deploy -p force-app -u <org-alias>
sfdx force:user:permset:assign -n ACA_Admin -u <org-alias>
```

### One-time org setup (required)

This app uses a **self-callout** to your org’s Tooling API using the current session.

1. Setup → **Remote Site Settings** → New
2. Remote Site Name: `ACA_ThisOrg`
3. Remote Site URL: your org domain, e.g. `https://<your-domain>.my.salesforce.com`
   - Find it in Setup → **My Domain**
4. Save

### Use the Analyzer

Open Salesforce App **ACA Lab** → **Convergence Analyzer** tab.

1. Pick an object API name (e.g., `Account`)
2. Click **Run Analysis**
3. Inspect:
   - automation units (flows + triggers)
   - cycles
   - suggested minimal reproducers

## License

Apache-2.0. See `LICENSE`, `NOTICE`.
