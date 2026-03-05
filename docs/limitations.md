# Limitations

This tool uses conservative heuristics for extracting read/write effects from Flow metadata and trigger bodies.

- Acyclic graph => convergent under the model.
- Cycles => potential oscillation; runtime conditions matter.

Use as a guardrail, not a replacement for runtime testing.
