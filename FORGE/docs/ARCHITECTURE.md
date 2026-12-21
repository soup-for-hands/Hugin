> Historical reference for 0.2.0. See HANDOFF.md, DIARY.md and SOURCES.md for 0.9.0.

# Runtime and data

FORGE.toc loads Data.lua, Core.lua, Window.lua in order. Each receives the private addon namespace. Window owns event handling and reuses controls. Login initializes per-character state. The first slash command constructs the frame. Inventory and skill events refresh an open window on a short delay. Reopening or using My skill selects the detected stage via /forge bs. The user manually controls a batch to avoid silent changes. Recap saves at PLAYER_LOGOUT and caps history at ten.

Core exposes guarded adapters for skill line 164, carried counts and optional Auctionator v1. Market calculations use integer copper. Input value includes carried goods. Shopping cash uses deficits. Net scenario is floor(asking price × quantity × (100 − selected fee) / 100) less inputs. This starter route assumes one output per craft. Ask age is unavailable. Money differences include transfers. No cross-character sharing or remote transmission.

## Pack schema

Data.lua holds the revision and source defaults inherited by records. Route rows use inclusive lower and exclusive upper skill bounds, estimated crafts, output item ID, display name, reagent counts per craft keyed by item ID, and original note. Stage ranges do not assert unlock conditions. Gear rows use item ID, label, slot label, equipment slot, source name, hint, optional faction, optional quest ID and minimum quest level. Expand into separate item and acquisition records before supporting multiple paths. A reservation is a copy of requirements plus source revision. Revision mismatches are visible. Never erase user state on pack changes.

## Source review

Reviewed 2026-12-20. Recheck live after patches. These are references, no third party addon code or textures are bundled.

- https://www.wow-professions.com/forever/blacksmithing-leveling-guide — first fourteen crafting stages, quantities and reagents.
- https://www.wowhead.com/forever/guide/shadowfang-keep-dungeon-overview-location-rewards and https://www.wowhead.com/forever/quest=1014 — selected SFK sources, quest and locations. Use /forever/item=ID for item checks.
- https://foreverbase.org/en/addons/install/ — TOC baseline 16001.
- https://worldofwarcraft.blizzard.com/en-gb/news/24315281/ — check Forever hotfixes during maintenance.
- https://docs.wowaddons.gg/guides/data-pack — possible future source. Metadata endpoint returned HTTP 401 during research. Verify access, attribution and rights per table before importing. No data from this pack is included.

Manual updates first. Run the offline source checker against a saved guide and inspect every difference. A failed parse is not a deletion. A client version change is not proof of changed data. Same-build hotfixes can be missed. Future desktop updates should validate typed data against trusted release manifests, retain rollback copies and flag conflicts. Never execute arbitrary downloaded Lua from a data feed.
