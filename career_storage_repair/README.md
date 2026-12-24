# Career Storage Repair v0.1.0 Experimental

Free script mod for LIMP MODE 0.6904. Adds **REPAIR ALL PARTS (FREE)** directly below the capacity bar in the open storage column. It restores recognized stored used parts and their packaged children to 100% raw condition, resets the prior repair-share (so condition + share stays at 100%), and sets batteries to full native charge. New stacked parts are unchanged. No payment, no quantities changed, no fluids consumed, no vehicle-installed parts or player inventory changed.

## Install
1. Back up your Career save. Extract the `career_storage_repair` folder into the game's local mods directory (use the in-game Mods page's folder shortcut).
2. Enable script mods and Career Storage Repair in the Mods page and restart the game.
3. Launch your solo hosted Career world, open your house storage, and press the button in the storage column. Close and reopen to verify the new condition; save, exit and reload to confirm persistence.

Only a solo Career host (including an active hosted session with zero connected peers) may run this mod. It supports ordinary base/house storage, owned RP house storage and loaded placed storage; team workshop parts storage uses its native book. It is intentionally unavailable on the CARS tab, dumpsters, profile central storage, corpses, guests, or with other connected players. Unknown part IDs are skipped. Normal game save timing applies; the mod does not force a disk write.

## Testing
Reviewed against the supplied 0.6904 scripts and official script modkit. Headless Godot 4.8 mock tests passed for insertion, authority gates, restoration, nested parts, preservation and both storage write routes. Actual LIMP MODE runtime, controller navigation, persistence after restart and compatibility with other mods require live user testing. Script mods may disable achievements/leaderboards. For diagnostics search godot.log for `[StorageRepair 0.1.0]`.

## License and distribution
Free community mod; no proprietary assets, game scripts or modkit redistributed.
