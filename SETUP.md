# Setup / Install

## Deploy

```bash
sfdx force:source:deploy -p force-app -u <org-alias>
sfdx force:user:permset:assign -n ACA_Admin -u <org-alias>
```

## One-time org configuration (required)

The analyzer queries your org’s Tooling API by calling back into the org using the current session.

### Add Remote Site Setting

Setup → **Remote Site Settings** → **New**

- Remote Site Name: `ACA_ThisOrg`
- Remote Site URL: your org domain URL (Setup → My Domain)

## Open the app

App Launcher → **ACA Lab** → **Convergence Analyzer**
