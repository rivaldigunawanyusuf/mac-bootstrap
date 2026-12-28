---
name: figcraft-design
description: Design, iterate, review, and hand off UI/UX interfaces in FigCraft (local Rust Figma alternative) with minimal token usage and maximum quality (desain, tampilan, wireframe, prototype, vibe design, `.figcraft`). Defaults to CLI-first (`figcraft-cli`) with zero MCP startup overhead and live window auto-reload; automatically uses `figcraft` MCP tools when loaded.
---

# FigCraft Vibe Design (CLI-First, Token-Efficient)

Create and edit real, layered `.figcraft` files with **maximum visual craft** and **minimal token cost**.

## Mode Selection (Automatic)

1. **CLI-First (Default — 0 MCP schema tokens):** Use `figcraft-cli` via shell whenever the `figcraft` MCP tools are not loaded (or for batch builds, audits, and exports).
   - Default workspace: `~/Documents/Resources/ArtCraft/Agents/FigCraft`.
   - Every save to an open `.figcraft` file (`--in-place`) automatically triggers live reload (`file.refresh`) in the open FigCraft window as long as it has no unsaved edits.
2. **Live MCP (When Loaded):** If `figcraft` MCP tools (`create_node`, `batch`, `screenshot`, `wait_for_changes`, etc.) are available in the session, use them directly — e.g. after running `figcraft-mcp on` or in a project configured with `figcraft-mcp init`.
   - Keep token use low even in MCP mode: batch edits with `batch`, inspect subtrees with `get_node` (small `depth`) instead of dumping the full tree with `inspect_document`, and render previews at scale 1 during iteration.

## CLI-First Workflow (Plan -> Batch Build -> Verify -> Refine)

1. **Inspect / discover cheaply:**
   - Existing file summary: `figcraft-cli info design.figcraft`
   - Look up only needed commands: `figcraft-cli commands --filter <keyword>` (e.g. `template`, `autoLayout`, `variable`, `component`, `design`, `icons`).
   - Fast start: start from a built-in template via `file.newFromTemplate` (mobile app, landing page, dashboard, design system starter, wireframe kit, social sizes, slides, icon set, watch face).
2. **Design intentionally (no generic AI slop):**
   - Define variables/tokens first (colors, spacing, radii, type; Light/Dark modes if relevant) and bind paints with `{"$var": "Collection/name"}`.
   - Establish clear visual hierarchy, generous whitespace, cohesive palette, purposeful typography, and WCAG AA contrast (4.5:1 text, 3:1 controls).
   - Pair with `frontend-design` / `ui-ux-pro-max` / `craft-kit` design references when crafting aesthetics.
3. **Build in one atomic script (`figcraft-cli run`):**
   - Write a JSON array (or JSONL) of `{"command": "<id>", "params": {...}}` commands to a temp/scratch file and run:
     ```sh
     # New file
     figcraft-cli run build.json --out ~/Documents/Resources/ArtCraft/Agents/FigCraft/app.figcraft
     # Update existing file (single undo step + auto-reloads in open FigCraft window)
     figcraft-cli run patch.json --in design.figcraft --out design.figcraft --in-place
     ```
   - Coordinates are page units (1 unit = 1 px at 100%), x right, **y down**, `x`/`y` relative to parent frame.
   - Inside auto-layout frames, set `layout`, `gap`, `padding`, `mainAlign`, `crossAlign`, `sizingH`/`sizingV` (`fixed`, `hug`, `fill`) instead of manual `x`/`y`.
   - Make repeated UI components (`component.create` + `instance.create`), variants (`component.combineVariants`), and properties (`component.addProperty` / `component.bindProperty` / `instance.setProperties`).
   - Use real icons (`icons.search` / `icons.insert`) instead of crude hand-drawn shapes.
   - Colours are `"#RRGGBB"` or `"#RRGGBBAA"`; `"none"` or `null` clears fill/stroke.
4. **Always verify visually & audit:**
   - Run `design.audit` (and `design.fix` for auto-fixable spacing/radius/type/contrast/copy/naming issues) inside your script or a follow-up `figcraft-cli run`.
   - Render a lightweight preview for iteration, then a crisp final render:
     ```sh
     figcraft-cli render design.figcraft -o preview.png --scale 1   # iterate
     figcraft-cli render design.figcraft -o final.png --scale 2     # final check
     ```
   - Always inspect the rendered PNG before finishing to catch clipping, misalignment, overflow, contrast, and spacing issues.
   - Export assets with `figcraft-cli export design.figcraft -o out/ --format svg` (or `png`, `jpg`, `webp`, `pdf`).

## Live MCP Toggle (Optional)

If the user asks to watch changes live keystroke-by-keystroke or use comment-loop automation (`wait_for_changes`):
- Project-only (recommended): `figcraft-mcp init /path/to/project`
- Global temporary toggle: `figcraft-mcp on` (and remind to run `figcraft-mcp off` afterward to save ~14.3k tokens/session)
- Check status: `figcraft-mcp status`
- Note: live window mode requires **Preferences › AI agents… › Let AI agents use this window** enabled inside FigCraft.
