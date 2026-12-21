# 0.24.0 — optional Community Data integration

1. Install FORGE normally, preserve WTF. Default FORGE catalogue and all existing functions work without extra addon.
2. Install the **community** ForeverDB package (project foreverfraddons/forever-db, not the same as ForeverDB.net Companion). In GitHub Releases download `forever.zip` (about 4.4 MB compressed, Dec 2026) and extract ForeverDB into your WoW Forever AddOns folder. Full/locales packs are unnecessary for this adapter. Alternatively use Desktop/Update-Community-Addon.bat (Windows, Python 3.10+, WoW closed).
3. In game `/fg data copper ore`, `/fg data blacksmithing bronze`, `/fg data <quest or NPC name>`. Searches in Ask and normal Quick Search now include the optional data while enabled. Source buttons in items, gear and crafts open their community references. `/fg data off` disables the integration; reload releases its memory if no other addon loads it.
4. Check `/fg check`. If provider absent/incompatible, no automatic planner or data changes are made. You can play normally.
5. The adapter checks ForeverDBAPI.VERSION and SCHEMA (1) and uses the documented API. It never writes to provider tables or SavedVariables; world coordinates are not guessed when map positions are missing. Explicit faction-only quest/vendor results are filtered. Drops preserve sample count if available. Recipe details show known threshold/reagent differences from FORGE's current planner pack but do not modify cost or skill calculations.

## Verification to do in the actual game
- Check an unfamiliar quest giver, a source NPC, a vendor and a recipe. Ensure the real provider version loads, correct faction and correct coordinate in the client's map.
- Check normal Quick Search after enabling, disable and reload; confirm responsiveness while typing and memory usage (the main provider lives separately). Check recipes with multiple outputs and learned recipe status against the profession UI.
- The 0.23 scanner test plan remains mandatory: AH browse, paginated exact search, owned auctions, throttling, grouped price handling, depositions, receipts. No new trading actions.
- This is not a full database replacement. The existing curated catalog/gear model stays functional. The larger community dataset is not bundled and is optional. Its records may use Classic fallback, and are not all verified. No paid ForeverDB API is needed.

Upstream community sources, documentation and licenses: https://github.com/foreverfraddons/forever-db ; API: https://github.com/foreverfraddons/forever-db/blob/main/API.md ; build workflow: https://github.com/foreverfraddons/forever-db/blob/main/.github/workflows/build.yml . Credits retained. Separate project from ForeverDB.net.
