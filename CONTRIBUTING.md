# Contributing

## Scratch org setup

```bash
sfdx force:org:create -f config/project-scratch-def.json -a aca_dev -s
sfdx force:source:push
sfdx force:user:permset:assign -n ACA_Admin
sfdx force:org:open
```

## Run tests

```bash
sfdx force:apex:test:run -c -r human
```
