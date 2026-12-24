# Career Customer Call v0.2.1 Experimental
LIMP MODE 0.6904. Free. Replace the old career_customer_call folder and restart. Back up the save first.

- Existing CALL CUSTOMER button schedules finished-car pickup in three in-game minutes, without changing the promised deadline.
- Automatically adds 24 in-game hours once to eligible accepted unfinished jobs, including existing eligible jobs, on their next workshop tick. Enabled by default. The marker is saved with the job.
- CALL CUSTOMER (+24H) adds another 24 hours manually. The clipboard refreshes to show the new deadline.
- ESC > Mods has Enable and Disable automatic +24h controls. The preference is saved on the machine. Disabling does not undo extensions.
- Only host-controlled team customer jobs with a deadline and a customer who has left are eligible. Jobs with customers waiting onsite, completed jobs, jobs already called for pickup, and own-car jobs are excluded. Existing late flags are not cleared. Extensions may affect native reward/review calculations.
- No additional script replacements beyond v0.1.1. No original game files changed.

## Testing
Confirm both replacements active. Record an existing unfinished eligible deadline before installation and after loading; expect +24h. Save/reload and confirm no additional automatic extension. Test manual +24h, disable/enable via ESC > Mods, accept a new job, and test the original early pickup. Inspect [CCC] log lines. Godot compilation and gameplay not verified by the author for this build.

## v0.2.1 watchdog correction
Synchronizes native accepted-job expiry to at least the extended pickup time plus native grace. Repairs active v0.2.0 automatically marked jobs on workshop ticks; manual-only legacy extensions cannot be identified reliably. Already cancelled jobs are not restored. Test beyond the original pickup and original accepted-job expiry, then save/reload and complete the job. Check [CCC] expiration synchronized logs. Existing late flags are not cleared.
