---
name: opencode-themes
description: Complete reference for creating OpenCode TUI themes — JSON color definitions for UI, diffs, markdown, and syntax highlighting with dark/light mode support. Load when creating or editing themes.
---

# Creating OpenCode Themes

## File Location

- Project: `.opencode/themes/<n>.json` (filename = theme name)
- Global: `~/.config/opencode/themes/<n>.json`
- Schema: `https://opencode.ai/theme.json`

## Theme JSON Structure

```json
{
  "$schema": "https://opencode.ai/theme.json",
  "defs": {
    // Optional: reusable color definitions
    "brand": "#88C0D0",
    "bg_dark": "#2E3440",
    "bg_light": "#ECEFF4"
  },
  "theme": {
    // REQUIRED (minimum 6 keys)
    "primary": "#88C0D0",
    "secondary": "#81A1C1",
    "accent": "#B48EAD",
    "text": "#D8DEE9",
    "textMuted": "#4C566A",
    "background": "#2E3440",

    // ... plus 40+ optional keys (see full list below)
  }
}
```

## Color Value Types

```json
"#88C0D0"                           // Hex color (same for dark and light)
3                                   // ANSI color code (0-255)
"none"                              // Terminal default (transparent)
"primary"                           // Reference to another theme key
"brand"                             // Reference to a defs entry
{ "dark": "#2E3440", "light": "#ECEFF4" }  // Dark/light mode variants
{ "dark": "brand", "light": 12 }    // Mix references and values
```

## Required Keys (6)

`primary`, `secondary`, `accent`, `text`, `textMuted`, `background`

## All Available Keys

### Core UI
`primary`, `secondary`, `accent`, `error`, `warning`, `success`, `info`,
`text`, `textMuted`, `background`, `backgroundPanel`, `backgroundElement`

### Borders
`border`, `borderActive`, `borderSubtle`

### Diff Colors
`diffAdded`, `diffRemoved`, `diffContext`, `diffHunkHeader`,
`diffHighlightAdded`, `diffHighlightRemoved`,
`diffAddedBg`, `diffRemovedBg`, `diffContextBg`,
`diffLineNumber`, `diffAddedLineNumberBg`, `diffRemovedLineNumberBg`

### Markdown Rendering
`markdownText`, `markdownHeading`, `markdownLink`, `markdownLinkText`,
`markdownCode`, `markdownBlockQuote`, `markdownEmph`, `markdownStrong`,
`markdownHorizontalRule`, `markdownListItem`, `markdownListEnumeration`,
`markdownImage`, `markdownImageText`, `markdownCodeBlock`

### Syntax Highlighting
`syntaxComment`, `syntaxKeyword`, `syntaxFunction`, `syntaxVariable`,
`syntaxString`, `syntaxNumber`, `syntaxType`, `syntaxOperator`, `syntaxPunctuation`

## Complete Example (Nord Theme)

```json
{
  "$schema": "https://opencode.ai/theme.json",
  "defs": {
    "nord0": "#2E3440", "nord1": "#3B4252", "nord8": "#88C0D0",
    "nord9": "#81A1C1", "nord11": "#BF616A", "nord14": "#A3BE8C"
  },
  "theme": {
    "primary": { "dark": "nord8", "light": "#5E81AC" },
    "secondary": "nord9",
    "accent": "#B48EAD",
    "text": { "dark": "#D8DEE9", "light": "nord0" },
    "textMuted": { "dark": "#4C566A", "light": "#434C5E" },
    "background": { "dark": "nord0", "light": "#ECEFF4" },
    "error": "nord11",
    "success": "nord14",
    "syntaxKeyword": "nord9",
    "syntaxString": "nord14",
    "syntaxComment": "#4C566A"
  }
}
```

## Minimal Theme (just override what you need)

```json
{
  "$schema": "https://opencode.ai/theme.json",
  "theme": {
    "primary": "#FF6B6B",
    "secondary": "#4ECDC4",
    "accent": "#FFE66D",
    "text": "none",
    "textMuted": 8,
    "background": "none"
  }
}
```

Using `"none"` for text/background inherits terminal defaults — blends with any terminal theme.

## Usage

- Activate: `/theme` command in TUI, or `"theme": "mytheme"` in opencode.json
- Requires truecolor terminal (`echo $COLORTERM` → `truecolor` or `24bit`)
- Built-in themes: `opencode`, `system` (adapts to terminal), and several others
