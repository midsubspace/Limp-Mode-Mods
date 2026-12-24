# Repository changelog

## Career Workshop Storage Fix 0.1.0 Experimental
- Verified native workshop parts-chest display bug: old items-only flag hides used entries on both grids even though the workshop book accepts them.
- Standalone UI-only fix uses native full grids and transfer callbacks, no script replacements or direct inventory writes.
- 18 isolated mock checks passed; native live verification pending. User log confirms Remote Storage 0.1.1 mounted 2/2 targets, but transactions remain unverified.

## Career Remote Storage 0.1.1 Experimental
- Remove rejected CarController replacement; use already accepted UI target InteractionMenu timed completion and native request_work instead.
- Fail closed without actual transaction hook, revalidate source and tools, stage one real part before native payment. 32 mock checks passed; new native loader/live testing pending.
- Retain 0.1.0 exact archive; that build failed native compatibility and should not be installed.

## Career Remote Storage 0.1.0 Experimental (2026-12-23)
- Native workshop part choices from owned storage, with personal-first payment and exact used-entry validation.
- 21 isolated Godot checks pass. Exact ZIP, source, tests and documentation committed; live testing pending.

## Career Storage Repair 0.1.0 Experimental (2026-12-23)
- Added free stored-part restoration and battery recharge for solo Career hosts.
- Included source, exact installable ZIP, headless mock regression tests and updated design/handoff/status.
- Native source reviewed; in-game test and persistence verification pending.

See individual mod CHANGELOG.md files and Git history for earlier builds.
