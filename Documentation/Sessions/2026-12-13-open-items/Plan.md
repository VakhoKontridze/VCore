# Open Items

Shape: solo. The user: "Fix everything that needs fixing."

- **G1. `AlignedGridLayout` caps an item to the container's width.** An item wider than the container is proposed the container's width, so its text truncates or wraps by its own rules, and it stays in its own row, inside the bounds. An item that fits is measured and placed exactly as today. With no finite width proposed, nothing is capped. An item that ignores the proposal, such as one with a fixed size, keeps its own width, as today.
- **G2. `Locale.isEquivalent(to:current:)` becomes `isEquivalent(to:fallback:)`**, as the parameter only fills in what either locale leaves out. The parameter is unreleased, so its changelog line is edited, with no deprecation.
- **G3. A JSON `null` is left out of a multipart form**, rather than sent as the text `<null>`, at whatever depth the builder reaches.

## Ledger

- Plan -- written -- `Plan.md`
- Build -- done -- `Handoffs/3-library.json`
- Verify -- two regressions and six smaller points, fixed -- `Handoffs/4-verify-library.json`
- Ruling: a proposed width of 0 caps nothing -- a layout with no width is placed 0 wide, which would hide every item -- a chip in a container really 0 wide overflows, as before
