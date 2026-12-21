# FORGE 0.24.0
Optional community knowledge integration; see docs/DATA-0.24.0.md. The original catalogue and market core remain intact.

# FORGE 0.23.0 • Personal Alpha
Read-only native AH scanner, dynamic watchlist, bounded listing history and cautious market-demand estimates. Open AH, /fg markets, enable Auto scan; /fg scanner for alerts and /fg radar → Hot for candidates. Use the standard AH for all transactions. Existing settings and character saves are retained. The scanner is experimental until live-tested. Desktop Bridge is unchanged. See docs/MARKET-0.23.0.md.

# FORGE 0.22.0 • Personal Alpha
Use /fg ask, /fg realm and /fg check. Install the bundled desktop companion 0.2.0 separately for optional public AH data. See START.txt and docs/BRIDGE.md. Earlier notes below are historical.

# FORGE 0.21.0 • Personal Alpha
FORGE Intelligence for WoW Forever 1.60.1. Open /fg home and click the Intelligence heading or use /fg intel. Test previews a notification. All tips is the default per character. Important restricts interruptions to readiness and skill caps. Off keeps the panel available. See START.txt for installation, docs/HANDOFF.md for implementation and docs/TESTS.md for client checks. Earlier versions follow.

# FORGE 0.20.0 • Personal Alpha
Combined character, dungeon and context update for WoW Forever 1.60.1. Open /fg next, /fg runs or /fg gear. Use /fg check to confirm the installed build. Personal Alpha is for local playtesting. Keep the existing WTF directory. See START.txt, docs/HANDOFF.md and docs/TESTS.md. Earlier notes below are historical.

# FORGE 0.17.0 • Personal Alpha
Use /fg home, /fq, /fg study, /fg gear, /fg goals, /fg milestones or /fg recap. See START.txt for installation, docs/HANDOFF.md for current behavior and docs/TESTS.md for client checks. Existing character saves stay in WTF.

# FORGE 0.16.2 • Waylaid crates
Open /fg crates or use Professions → Waylaid crates. Automatic bag detection, per-bundle shortfall, price comparison and an Auctionator lookup for missing quotes. See docs/HANDOFF.md and docs/TESTS.md.

# FORGE 0.16.1 • Personal Alpha
See START.txt, docs/HANDOFF.md and docs/TESTS.md. Use /fg markets for auction resale, bags and the automatic transaction history. Optional scan requests and automatic mailbox updates are in Settings → Market settings. No automated purchases. Older notes below are historical.

# FORGE 0.16.0 • Core
See docs/CORE-0.16.0.md for the current status, client verification checklist and backlog. /fg crates for bundles, /fg runs for dungeons, /fg study for training priorities, /fg goals for savings. Sales can be confirmed against tracked purchases. Only record a sale once. Price estimates depend on your own observations. Prior notes follow.

# FORGE 0.15.4
/fg portfolio tracks purchases at weighted cost by item ID. Log net sales manually, including partial sales. /fg trades shows the latest 500 and can undo the most recent. Seller receipts inform demand only. Open profit uses asks less configured fee. No lost deposits, bank reconciliation, split variants, crafting consumption or automatic attribution of farmed goods.
/fg sales → Read receipts or opt into Auto mail before collecting. Buyer invoices require one matching attachment and a positive bid. Do not book the same purchase manually. Up to 5000 purchase fingerprints retained through expiry plus one day. Identical replacements within two minutes may collide. Undo retains the fingerprint. Return counts describe mail still visible on the latest read. English subject hints for expired/cancelled auctions and the returned-mail flag never change holdings. Missing fields can skip purchases.
/fg scanner uses optional Auctionator scan hooks. Keep AH open. Auto scan can replace searches. Bell for price targets on scan or qualifying flips on exact depth. Verify before buying. /fg acc compares last 28 days, minimum five previous dates. No automated purchases. Client testing required.

# FORGE 0.15.3
Use /fg raids and /fg terminal. See START.txt and docs/TESTS.md. Search leads replaces Search flips. No automated transactions.

# FORGE 0.15.2 · Market terminal

Use /fg terminal after scanning with Auctionator. Open /fg restock for stock targets and /fg gph for timed activities. Read START.txt for data requirements, then docs/TESTS.md. All decisions and transactions remain manual.

# FORGE 0.15.2 · Personal sales

Open /fg sales while at the mailbox before taking auction proceeds. Auto mail is optional and disabled by default. See START.txt and docs/TESTS.md.

# FORGE 0.15.2 · Trading

Open professions, scan with Auctionator, then /fg gold. See START.txt for the board, queue, shopping, price alerts and manual playtest. Use /fg markets, /fg queue, /fg shopping and /fg deals. All amounts are estimates. No buying, posting or crafting automation.

# FORGE 0.15.2 · Private Forever playtest

Use /fg advice, /fg quests and /fg run sfk. Open Route & prereqs from any dungeon quest. See START.txt and docs/TESTS.md. Keep the optional Bridge outside AddOns.

# Modular Overview · 0.15.2

Use /fg layout for six editable character profiles. Choose Pin here in a dungeon detail view. Settings can hide Journal while retaining your notes. See docs/TESTS.md for client checks.

# FORGE 0.15.2 · Private Forever playtest
Close WoW completely. Back up FORGE and the character's SavedVariables. Replace the entire _forever_/Interface/AddOns/FORGE directory, not just individual files. Old Bindings.xml must be gone. The only required folder is FORGE. Leave Bridge outside WoW.
Use /forge help for commands, /forge home for Overview and /fq for search. Configure your key in FORGE Settings. The first real login asks before showing Overview. Disable logging via /forge sync off. No external service is required.
Start with ../START.txt (Swedish). Current developer notes: docs/HANDOFF.md, DIARY.md, TESTS.md and SOURCES.md. Other planning documents describe earlier milestones.

Try /fq # Faldrim Anvilmar or Dungeons → Loot. Select a boss and click a drop to compare. Quest rewards are under Quests. All 29 instances have loot views. Coverage is partial. Open your own profession window and click Refresh in Compare crafts.
