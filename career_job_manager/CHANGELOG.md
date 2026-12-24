# 0.1.4 experimental

- Add host-only, 10-second diagnostic snapshots to godot.log; sample again after toggle changes.
- Include native house switch, working hours, tutorial, NPC readiness, job-dice counters, due queue, unfinished cap, driveway, arrivals and possible reroutes.
- Preserve the existing three 0.1.3 replacement scripts unchanged. No house job generation, scheduling, or game preference changes.
- Game version 0.6903. Live game runtime verification pending.

# 0.1.3 experimental

- Declare game_version = "0.6903" in [meta].
- Retain diagnostic logging and host suppression logic.
- Document emergency brake recovery.
- Runtime verification pending.

# 0.1.2 experimental

- Correct host authority checks in scheduler, SMS and phone listings.
- Log host status and suppression events.
- Preserve tutorial exceptions and accepted jobs.
- Runtime testing pending.

# Changelog

## 0.1.1 experimental
- Allow preference button interaction even in network sessions; suppression remains solo-only.
- Defer API initialization and retry on toggle if needed.
- Log initialization, focus, press, write result, readback and job gate transitions.
- Defer rebuilding settings until after button callback.
- Not runtime tested.
