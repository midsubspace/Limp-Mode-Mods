# Start here in a new chat

Repository: https://github.com/midsubspace/Limp-Mode-Mods
Read README.md, BUILD_STATUS.md, DESIGN.md, ROADMAP.md and the relevant mod README/CHANGELOG before changing code. Quinn requests every build committed as developed, including experimental/failed builds when an artifact exists, with design notes and handoff updates. All software and hosting must remain free. Keep version history. Do not mark stable without explicit live test confirmation.

The initial latest-only import is organized in top-level mod folders and builds/; the SHA256SUMS file identifies original ZIP bytes. Do not regenerate an existing archive. Customer Call v0.1.1 remains available in previous Git history; Remote Garage v0.1.1 stays stable. Current game target 0.6904, but Job Manager and Teleport archives declare 0.6903. Do not silently change target manifests. Use supplied modkit and game source for local verification, never upload proprietary PCKs, game scripts, private saves or logs. Keep mod IDs stable; preserve native authority, payment, inventory checks and the native house-job toggle.

## Next work
1. Customer Call 0.2.1: test past original deadline and original accepted-job expiry, pickup, review and reload persistence. 0.2.0 extended displayed date but customer still collected early/late; 0.2.1 synchronizes separate expiry watchdog. Manual-only legacy extensions cannot be reliably identified.
2. Remote Shopping 0.3.0: test all-store catalog, search and filters, owned car/job selection, cart quantities and totals, mixed-store sequential checkout, rejection rollback and retained unpurchased units. 0.2.2 native purchases confirmed on solo host. Do not bypass native buy validation or reveal undiagnosed parts. Cart is session-memory; cap 50 offer units.
3. 24/7 Customers 0.1.1: startup override reported; test overnight customer arrivals and broader native business-hour effects.
4. Job Manager 0.1.4: user reported working, but verify house customer arrivals independently of breakdown toggle; inspect [CJM DIAG] logs. Workshop/tuning Jobs phone integration remains pending.
5. Teleport 0.1.1: test Starter Home in Coms Camdem and return, keep solo and map guards.
6. Remote Garage 0.1.1: stable; loaded eligible owned vehicles only. Investigate unloaded vehicle support using verified APIs, not direct save manipulation.

7. Storage Repair 0.1.0 Experimental: real game source reviewed; mock tests pass. Button injected at storage_panel._chest_bar parent. Career solo host can have Net.active=true; require no peers, host authority. Verify screenshot home chest, press, close/reopen, save/restart, compare condition, charge, fluids/quantity and bag. Logs prefix [StorageRepair 0.1.0]. Workshop uses native career book write; house/placed uses Inventory._after_change and native keeper. No protected replacements, no proprietary files. Do not mark stable before Quinn confirms.

For each next build: record changes and limitations, increment manifest version deliberately, retain original mod ID, validate ZIP and local tests, upload exact files and docs to GitHub, verify the branch/tree and report commit hash. Experimental is not stable. Do not invent live testing.

8. Remote Storage 0.1.0 Experimental: read career_remote_storage/DESIGN.md and README. Three allowed replacements, detached native action preview, marker crstorage_source_v1, exact used identity, debit at native payment, solo host only. Workshop book, owned live house/placed inventory and unloaded owned house save state. Do not fall back to saved state for an inaccessible live chest. Native return/refund goes to bag. Test logs prefix [RemoteStorage 0.1.0]. Run `bash career_remote_storage_tests/run.sh`; mocks pass, no live verification yet. Test missing tools, cancellation, stale stock, condition, save/reload and coexistence before promotion. Do not expand to general inventory spoofing.
