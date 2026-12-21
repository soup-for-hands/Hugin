# Bridge 0.2.0 • 21 December 2026

Reads FORGE2 messages through the existing loopback viewer. Region, rules, faction, fee and savings goal are included. On demand only, Bridge requests three public Umbral Market feeds over HTTPS for the EU Horde PvP house. No character data, cookies or credentials are required by the requests. The provider receives IP and user agent. Requests are limited to one batch per hour per running Bridge. Data stays in memory. The price provider and item names are linked directly in Bridge. No communication back into the game.

The latest character snapshot must match EU PvP Horde. A blank realm name is valid in Forever. Unknown rules and contradictions pause comparison. House 113, set A is provisional. Monitor checks the house listing, item and history identifiers. Price snapshots expire after two hours and regional demand after 72 hours. Verify in-game before acting. No direct Blizzard OAuth integration in this build.

For suggestions, compare eligible materials and consumables with at least five listings, regional estimated volume of five per day and sale rate of 0.15. Use at least four distinct days within the last seven completed UTC days. The exit ceiling is the lowest of the lower historical market median, current low-end market and regional sale average. Require one silver net gain per unit and 12 percent return after the configured AH fee. Rank by gain times square root of capped regional volume times sale rate. Exclude ambiguous variants. Each unit must fit remaining gold after savings. No simultaneous cart, depth, guaranteed sale or deposit model. Search by plain name or ID includes items outside the suggestion filters. No timestamp here proves the player is still logged in.

Historical notes follow.

# Local bridge test • 0.1.2

Studied ForeverLink 0.4.47, specifically addon/ForeverLink/ForeverLink.lua (C_Log transport, bag and money events, padding) and companion/live.py (tailing and framing). Independent implementation. No ForeverLink install, MCP or account required.
https://github.com/hubeiqiao/foreverlink
https://github.com/hubeiqiao/foreverlink/blob/main/docs/ADDON-GUIDE.md
Reported near-real-time latency is theirs, unverified on this client. No Blizzard endorsement assumed.

The Lua side takes full snapshots of the current character outside combat. No quest log. Changed snapshots use FORGE2, Unix timestamp, sequence, chunk index/total, hex-encoded UTF-8 JSON. Chunks contain up to 360 source bytes. The local Go process polls General.log once per second, checks a 128-byte anchor on rotation and keeps only the last complete in-order snapshot. Startup scans up to the last 8 MiB. No local execution of log data. No authentication of log origin, verify displayed character and time. Loopback-only UI, random URL per run, no persistent history or analytics. This is a measurement tool, not a GPT connection. No third-party telemetry.

Developer commands from Bridge with Go 1.25, Python, lupa, Playwright and Chromium
    go test -buildvcs=false .
    go build -buildvcs=false -o /tmp/forgeview .
    python integration.py /tmp/forgeview
    GOOS=windows GOARCH=amd64 go build -buildvcs=false -trimpath -ldflags="-s -w" -o FORGE-Bridge.exe .
Set CHROME for a custom Chromium path. Integration uses a fake game environment, including game time and combat flags. Verify real log prefixes, file buffering, equipment, character names, Windows file access and launch. Do not infer observed latency from mocks.
