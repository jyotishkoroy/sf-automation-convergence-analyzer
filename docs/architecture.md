# Architecture

1. UI sends object API name to Apex.
2. Analyzer queries Tooling API for active record-triggered flows + active triggers on that object.
3. Extracts read/write sets (heuristics), builds a dependency graph (writes -> reads).
4. Detects cycles; produces cycle paths + minimal reproducer suggestions.
5. Stores a run snapshot in `ACA_Run__c`.
