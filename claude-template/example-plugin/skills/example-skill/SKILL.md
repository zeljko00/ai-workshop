---
name: example-skill
description: Demonstrates how a plugin bundles a skill. Loaded automatically when the plugin is installed and the user's request matches this description — replace with something useful for your domain.
---

# Example Skill (Plugin-bundled)

This file shows how a plugin ships a skill. When the user installs this plugin,
this skill appears in `/skills` under the plugin's namespace.

Replace this body with the actual knowledge your skill provides. Best practices:

- Be specific in `description:` — Claude picks skills by description.
- Reference `${CLAUDE_PLUGIN_ROOT}` if you need plugin-relative paths.
- Bundle deep-dive material in `references/*.md` and link to it from the body.
