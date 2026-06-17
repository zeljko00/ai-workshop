---
description: 'Explain how a piece of code or feature works'
agent: 'ask'
tools: ['read', 'search']
argument-hint: 'File, function, or feature to explain'
---

Explain: ${input:topic:what to explain}

Find the relevant source, trace the code flow, and explain:
- **What** it does (high-level purpose)
- **How** it works (step-by-step logic)
- **Why** it's structured this way

If there is a selection, explain this code:
${selection}

Use simple language — assume the reader is new to this codebase.
