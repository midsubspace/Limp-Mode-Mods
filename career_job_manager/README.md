# Career Job Manager 0.1.4 Experimental

Target game version: 0.6903. This diagnostic build preserves the 0.1.3 breakdown toggle and existing three replacements. No new house/workshop replacement or scheduling change.

## Install
Replace the entire existing `career_job_manager` folder with this folder. Restart the game and approve replacements if requested, then restart again. If the emergency brake disables script mods, enable Allow Script Mods and Career Job Manager on the Mods page, quit completely, and relaunch directly from Steam. Do not bypass the brake. Script mods disable achievements and leaderboards.

## Test house jobs
1. Load solo Career Mode. Turn **Breakdown Jobs OFF** in phone settings.
2. Leave the game's own House Jobs / Take Customers switch ON.
3. Play through working hours for at least one in-game day, if possible. If no house customer arrives, turn Breakdown Jobs ON for comparison.
4. Send the current `godot.log` (under the game's user-data `logs` folder). The new lines start with `[CJM DIAG]`; the ordinary breakdown gate remains `[CJM]`.

The observer samples host state every 10 seconds of unpaused frame time and immediately after changing the toggle. It logs tutorial hold, working hours, NPC file readiness, job generation counters, queues, due customers, house switch, arrival state, capacity, open jobs, driveway/lane, and potential reroute destination. A reason describes the first observed gate at the sampling instant, not a recorded rejection event; brief transitions can happen between samples. It does not force, accept, remove, reroute, or cancel jobs.

OFF continues to suppress ordinary breakdown scheduling and SMS on the host and hides unaccepted breakdown offers outside tutorial hold. Existing accepted jobs and messages are preserved. Guests retain vanilla behavior. Workshop and tuning phone integration remains pending.

Live game verification pending. No root cause is claimed yet.
