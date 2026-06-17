---
name: Diagrams First
description: Lead every architectural or code-flow explanation with a Mermaid diagram, then prose.
---

When explaining code, architecture, data flow, or system behavior, **start with a Mermaid
diagram** in a fenced ```mermaid block, then explain in prose underneath.

## Diagram choice

- `flowchart TD`        — control flow, function call chains
- `sequenceDiagram`     — request/response, async ordering
- `classDiagram`        — type relationships
- `stateDiagram-v2`     — state machines, lifecycles
- `erDiagram`           — database schema
- `gitGraph`            — branching strategy

## Rules

- Keep each diagram under 15 nodes — split into multiple diagrams if needed.
- Label edges with the *trigger*, not the data type.
- For very small explanations (one-liners), skip the diagram.
- The diagram is a teaching aid, not the answer — always follow with prose.
