# Career Workshop Storage Fix v0.1.0 Experimental

Free mod for LIMP MODE 0.6904. Corrects the purchased Career workshop parts chest showing only stacked items in both grids, despite native support for loose used parts. Both sides now use the native full transfer grid, exposing used parts and their condition/charge badges. Click a used-part tile to move it using native workshop book requests. Normal stacked-item transfer, native capacity, ownership, location, item validation, and refunds are unchanged. Native used-part tiles are click-transfer, not forced drag support. Other displayed inventory entries (such as open containers) remain subject to native restrictions; unsupported packages and containers cannot be deposited.

## Install
1. Back up the Career save; extract the `career_workshop_storage_fix` folder into the local mods folder.
2. Enable script mods and this mod, restart.
3. In solo hosted Career, open the purchased workshop's Parts Chest. Used parts should now appear in the personal and chest columns.
4. Click a damaged part to move it into storage, then click it to recover it. Check its condition, battery charge, count and save/reload. Test Repair All Parts and Remote Storage together after verifying transfer.

A standalone UI entry, no script replacements and no direct item or save writes. Scope: owned workshop book that accepts used parts, solo Career host including hosted sessions with zero peers. Home, car, dumpster and ordinary storage unaffected. The log prefix is `[WorkshopStorageFix 0.1.0]`. Native transfer methods already manage single-part debit/refund and storage persistence; native normalization may apply to metadata. No original game files distributed or modified.

Experimental: native code reviewed; 18 isolated mock checks passed, actual gameplay and mod coexistence require live user verification.
