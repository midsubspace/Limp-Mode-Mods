# Career Remote Storage v0.1.1 Experimental

Free script mod targeting LIMP MODE 0.6904. Use new and used replacement parts from owned storage in the normal workshop part-selection menu, without visiting storage first.

## Install and use
1. Back up your Career save. Remove the old entire mod folder (do not merge the old files). Extract the `career_remote_storage` folder into the local mods directory (use the in-game Mods page's folder shortcut).
2. Confirm only two replacement targets in the Mods page (interaction_menu and workshop_panel). Enable script mods and Career Remote Storage, then restart the game. Use solo hosted Career with no connected guests.
3. Open a vehicle's workshop repair panel and choose a single part to install or replace. Compatible remote options carry a **[Storage]** suffix; personal inventory choices are first. Start and finish the native repair as usual. Required tools must still be carried.
4. Inspect the car and storage afterward. One part should be removed only at native timed completion, and a used part should retain its condition and native metadata.

## Supported scope
- Team-owned repair/workshop storage book and house storage, including the saved state of an unloaded owned house.
- Loaded, owned, accessible placed chests. Unloaded placed chests are deliberately not searched.
- Single-part install/replace via the workshop panel; native part compatibility, work prerequisites, payment timing and installation remain in effect.
- Matching personal copies are used first, even if acquired after selection. No wholesale inventory mirroring. At completion one authoritative stored part is withdrawn and immediately staged in the real personal bag for native payment; no frame or await occurs between staging and the normal completion path. If native payment or installation refuses afterward, that part remains in or is refunded to the bag by ordinary game rules, not storage. Used parts are revalidated against the full selected entry, not a stale numeric index.
- Solo Career host only, including hosted sessions with Net.active and zero connected peers; no guest use. Inaccessible/ambiguous live chests never fall back to a saved copy.
- No remote tools, fluids, consumables, batch/Quick Jobs, whole-wheel cards, engine swaps, crane work, trading, dropping or selling. Tire/rim individual cards may work where native rules permit. Native old-part returns and failed-install refunds go to the personal inventory under ordinary game rules, not back to storage; normal capacity/overflow behavior applies.
- Other mods replacing workshop_panel.gd or interaction_menu.gd may conflict; test separately if needed. Script mods may disable achievements/leaderboards. No original files need modification.

## Test checklist
Reviewed supplied game 0.6904 and official modkit; 32 isolated Godot 4.8 mock checks passed. v0.1.0 failed the native loader on CarController inheritance; 0.1.1 removes that replacement completely. The previous two UI targets passed the old loader check, but the revised scripts still need native compilation and gameplay verification. If the transaction hook is missing, no remote choices or marked actions are permitted. Verify a new stack, used part condition, personal priority, cancel without debit, missing tool rejection, save/reload persistence, remote house while away, workshop storage, and a repair with Storage Repair also enabled. Log prefix: `[RemoteStorage 0.1.1]`. Send the log and screenshot of the repair menu if options are missing or a part is lost. Back up before live testing.

All software and distribution remain free. Only original mod code and documentation are distributed.
