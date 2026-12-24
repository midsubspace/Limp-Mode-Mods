# Build status (2026-12-23)

| Mod | Version | Declared game target | Repository artifact | Testing status |
|---|---|---|---|---|
| [Career Job Manager](career_job_manager/README.md) | 0.1.4 Experimental | 0.6903 | [ZIP](builds/Career-Job-Manager-v0.1.4-experimental.zip) | Diagnostic build reported working; house-job cause and workshop/tuning integration remain open. |
| [Career Teleport](career_teleport/README.md) | 0.1.1 Experimental | 0.6903 | [ZIP](builds/Career-Teleport-v0.1.1-experimental.zip) | v0.1.0 worked; new Starter Home destination awaits live test. |
| [Career Customer Call](career_customer_call/README.md) | 0.2.1 Experimental | 0.6904 | [ZIP](builds/Career-Customer-Call-v0.2.1-experimental.zip) | Deadline watchdog fix awaits live test; v0.1.1 previously confirmed stable. |
| [Career Remote Garage](career_remote_garage/README.md) | 0.1.1 Stable | 0.6904 | Existing source | Stable, user-confirmed; existing source unchanged. |
| [Career 24/7 Customers](career_24_7_customers/README.md) | 0.1.1 Experimental | 0.6904 | [ZIP](builds/Career-24-7-Customers-v0.1.1-experimental.zip) | Startup/override reported; overnight arrivals unverified. |
| [Career Remote Shopping](career_remote_shopping/README.md) | 0.3.0 Experimental | 0.6904 | [ZIP](builds/Career-Remote-Shopping-v0.3.0-experimental.zip) | Isolated tests passed; live test pending; v0.2.2 purchases worked. |
| [Career Storage Repair](career_storage_repair/README.md) | 0.1.0 Experimental | 0.6904 | [ZIP](builds/Career-Storage-Repair-v0.1.0-experimental.zip) | Native source reviewed; 17 headless mock checks passed; live testing pending. |
| [Career Remote Storage](career_remote_storage/README.md) | 0.1.1 Experimental | 0.6904 | [ZIP](builds/Career-Remote-Storage-v0.1.1-experimental.zip) | 32 isolated checks passed; latest user log shows 2/2 replacements active; live transactions pending. v0.1.0 native loader failed. |
| [Career Workshop Storage Fix](career_workshop_storage_fix/README.md) | 0.1.0 Experimental | 0.6904 | [ZIP](builds/Career-Workshop-Storage-Fix-v0.1.0-experimental.zip) | 18 isolated mock checks passed; in-game testing pending. |

The five experimental ZIPs were imported without rebuilding, together with their exact extracted source and original per-mod changelogs. The filename suffix (1) from the uploaded duplicates was removed from the GitHub paths only; archive bytes are unchanged. ZIP integrity passed for all five. See [SHA256SUMS](builds/SHA256SUMS.txt). Remote Garage was already committed; no replacement archive requested. Stable Customer Call v0.1.1 remains accessible through [previous stable source](https://github.com/midsubspace/Limp-Mode-Mods/tree/7f880181c3340d261404d89f29493d6df438c193/career_customer_call). Older per-mod README/changelog verification wording reflects the original archived build; this page records later user feedback, not new in-game testing. No new gameplay validation was performed in this transfer.

## Storage Repair 0.1.0
Newly built, not imported. Native 0.6904 storage source and modkit reviewed. Headless Godot 4.8 mock tests passed (17 checks, including direct inventory and workshop book routes). ZIP integrity and source equality checked; live storage UI, actual save/reload, gamepad and mod interaction remain unverified. No stable promotion.

## Remote Storage 0.1.0
Native game 0.6904 and modkit reviewed; 21 isolated Godot 4.8 mock checks passed. ZIP CRC and exact source correspondence verified. Native loader failed on copied base car_controller.gd (UI_MOD_ERR_PART_COMPILE); both UI replacements passed. Superseded; do not install. Original archive preserved.

## Remote Storage 0.1.1
Removed car_controller replacement entirely. 32 isolated headless Godot 4.8 checks passed, including fail-closed missing hook and cancel/late rejection. Native completion stages actual part and delegates to unchanged native payment. Exact ZIP/source verified. Revised native loader, UI, actual persistence, native refund and mod compatibility pending. Reproduce with `bash career_remote_storage_tests/run.sh`.

## Workshop Storage Fix 0.1.0
Native source and user screenshot/save confirm stale items-only grid flag; save still contains damaged battery, headlight and injector. Latest user log confirms Remote Storage 0.1.1 mounted 2/2 replacements, Storage Repair loaded; no remote withdrawal or repair mutation recorded in that log. No data loss established. New standalone UI-only fix passed 18 isolated Godot 4.8 mock checks; native runtime and transfer persistence pending. Reproduce with `bash career_workshop_storage_fix_tests/run.sh`.
