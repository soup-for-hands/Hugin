# Tester – pass 0005

- `cd FORGE && python tests/run.py` – 98 PASS-rader, inga rapporterade testfel; Lua 5.1 via lupa.
- Ny `FORGE/tests/ui26.lua` isolerad fixture i run.py: scrollbar och mushjul, min/max, första/sista intervall, inga nya widgets efter upprepad scroll, handlers och återanvändning, extrafilter och Back, tydlig Lead gap, Radar navigering och Inventory-sökning vid Back.
- `tests/mock.lua` simulerar Slider-metoder och OnValueChanged; `tests/alpha.lua` använder nya Filters-flödet.
- Native WoW (inklusive hur drag och mushjul fungerar över child frames), skala, hover och textwrap ej verifierade. Inga Desktop/Bridge-tester omkörda eftersom de inte ändrats. Ingen empirisk prestandamätning av faktisk spelklient eller ny spelbild.
