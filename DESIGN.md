# Mod design

Current game target 0.6904; Teleport 0.1.1 and Job Manager 0.1.4 retain their original 0.6903 manifests. Check actual engine and loader version before compiling. Remote Shopping 0.3.0 was checked using an isolated Godot 4.8 mock harness. Free independent mods; never redistribute proprietary game archives or modify original game files. Use permitted script replacements and native transactions; do not replace protected banking/authority scripts. Keep stable folder IDs. Back up saves and test solo host first.

## Modules
- Job Manager: breakdown toggle and diagnostics, separate native house customer setting; preserve accepted jobs.
- Teleport: verified destinations, starter home in Coms Camdem (-517.5, 0.12, 124); test new locations.
- Remote Garage: registry-only relocation of eligible stationary owned live cars to native garage spot; normal storage and retrieval fees; explicit refusal restores position; unloaded cars unsupported.
- 24/7 Customers: global business-hours override, also affects employees, sales and pickups.
- Customer Call: three-minute early pickup for finished jobs; automatic one-time and manual +24h extensions. Persist marker per job; synchronize cw_want_h and accepted-job expiration tracking; exclude roadside jobs and already returning customers.
- Remote Shopping: DeskMaster catalog and native retail transactions directly into inventory. Empty player town may permit location-neutral matching offers only; no location spoofing. v0.3.0 combines catalogs, cart, quantities, sequential checkout, vehicle/job filters, known missing parts and price comparisons. Stop on failure and retain unpurchased items. Do not reveal undiagnosed faults.

## Development workflow
Commit every build, including experimental and failed builds, with exact source, version, changelog, design notes and handoff updates. Stable status requires live user testing. Preserve previous working versions through Git history. Record evidence and limitations; verify branch head after writing.

## Artifact layout
- The top-level mod directories contain exact extracted source of the current imported build; their README and CHANGELOG are the original archive copies.
- `builds/` stores original installable ZIP bytes by canonical versioned filename and SHA-256 checksum. Keep one latest archive per initial backfill request; preserve all future build versions in Git history and versioned paths.
- Older stable source stays in prior commits. Use [BUILD_STATUS.md](BUILD_STATUS.md) to distinguish build publication from release readiness.
- Never include extracted game scripts, PCKs, modkit, private saves or player logs. Use game source only for local compatibility research.
- All imports should validate the ZIP and source/ZIP correspondence; check pushed tree blob hashes against local Git blob hashes.

## Career Storage Repair 0.1.0
Standalone entry; no [replace]. Discovers native StoragePanel via `storage_panel`; inserts a single button below `_chest_bar`, hides it when closed or in Cars tab. Rechecks Career and solo host (Net.active may be true, host/server, zero peers), drag, native keeper authority, chest script allowlist and plot/team rights on press. House/placed chest `_used_parts` written once, native `_after_change()` emits changed, persists through the native keeper and redraws; workshop adapter routes to career_storage._host_write with unchanged items and deep-copied used entries. Condition=1; repair_share=0 for repaired parts, consistent with native raw-condition display/invariant. Battery recognized by native PartSpec.part_type=battery, charge=1; recurse through children. Preserve counts, fluids, life factor, unfamiliar entries, bag and installed parts. No dumpster, corpse, profile central storage or multiplayer guests. Native disk save cadence unchanged. Isolated tests in tests/storage_repair; not a live game test.

## Career Remote Storage 0.1.0
Original modkit replacements extend WorkshopPanel, InteractionMenu and CarController. Detached inventory preview feeds native single-slot candidates; selected remote entries carry provenance and are rechecked at native payment. Prefer personal inventory. Native workshop book, live owned inventory or unloaded owned house state are mutually exclusive debit routes. Solo Career host with zero peers only. No global inventory spoof or remote batch/engines/tools/fluids. Native refunds and removed parts return to the bag. See [module design](career_remote_storage/DESIGN.md). Live integration and persistence not yet verified.

## Career Remote Storage 0.1.1 (supersedes 0.1.0)
User log showed copied base CarController failed to resolve while the two UI targets compiled. Remove controller replacement; hook InteractionMenu._finish_timed before unchanged native completion. Live method crstorage_transaction_ready_v011 gates rows, stale UI and start/finish. Native preflight and keeper denial precede debit; native add stages the exact one piece synchronously into real bag, then native request_work pays/installs. Late refusal leaves/refunds part to bag; no second storage credit. Unknown used-entry fields refused. See [design](career_remote_storage/DESIGN.md). Revised native compilation pending.

## Career Workshop Storage Fix 0.1.0
Native StoragePanel._refresh passes items_only for all career books, despite takes_used support on workshop books. Standalone entry watches native storage_panel grids and re-renders only owned workshop book grids with native TransferGrid.fill(items_only=false); first tile marker and deferred child-enter events track native refresh. Uses actual bag/book and native click transfers; no direct data writes or script replacement. Guard solo Career authority, native book capability, ownership and keeper readiness; no redraw during drag. Native capacity, used-part restrictions and normalization retained; full view also reveals any unsupported container tiles but cannot bypass native refusal. [Module design](career_workshop_storage_fix/DESIGN.md).
