> Historical reference for 0.2.0. See HANDOFF.md, DIARY.md and SOURCES.md for 0.9.0.

# Product decisions

A Forever database that knows the player and connects equipment, crafting, loot, markets and personal goals. Native Lua must be useful without GPT. The optional Windows companion is for external data, history, GPT and richer markets. No Docker. All buying, selling and gameplay stay manual. Never put API credentials in Lua or SavedVariables.

## What makes a recommendation useful

Read identity and faction automatically. No detection checkboxes. Infer spec when reliable with override for unusual builds. Consider current gear, availability, skill, quest completion, faction, budget, planned ingredients, likely replacement time, travel and alternatives. Include Skip, Defer and Unknown. Explain assumptions and evidence. An unlocked recipe or spell is not a purchase recommendation. Respect dismissed items and preferences.

## Scope

- Overview, Character, Database, Dungeons, Professions, Markets, Journal, Advisor. In the alpha the sections are narrower. Add tabs only when implemented.
- Aim to replace GearQuest, Pawn, What's Training?, Loot Triage, DungeonJournal, ForeverSecrets and Forever Loot Sparkles incrementally. Avoid duplicate alerts and allow opting out. Keep DBM, Details!, Threat Plates, BagBrother, Bagnonium, Auctionator, FlareUI, Node Sight and quality-of-life addons. Let Questie and RestedXP own quest routing. Read quest information for prerequisites, missed rewards, item retention and dungeon preparation.
- Adaptive profession leveling should account for chance of skill gain, learnability, vendor floor, existing inventory, future uses, Auctionator asks, market depth, deposits, actual sell-through and time. Split production where demand is thin. Offer cheap, quick, self-funded, profitable and balanced routes. Never treat missing data as zero.
- Journal doubles as a small notepad. Build goal-linked reservations, travel reminders, session recaps, and a character timeline. No separate what-if simulator.
- Optional GPT answers general veteran-level questions, including lore, macros, progression and trade-offs, grounded in versioned sources. Answers should be short during play. Investigate permitted companion overlay options before promising in-game streaming. Never imply a Lua HTTP connection.
- Full desktop Markets can add scan history, portfolio, realized cash accounting, manual trading opportunities, price alerts and conservative estimates. Listings are not completed sales. Optional corporate remarks should be dry and rare.
