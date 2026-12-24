# v0.2.1 Experimental
- Synchronize native accepted-job expiration with extended workshop deadlines.
- Repair active legacy automatically extended jobs.
- Mark new manual extensions for ongoing synchronization.
- Preserve existing early pickup and automatic settings.

# v0.2.0 Experimental
- Automatic one-time +24h deadline extension for eligible open jobs.
- Manual CALL CUSTOMER (+24H) button.
- Persistent automatic marker and machine preference via ModAPI.
- Existing three-minute pickup retained.

# 0.1.1 Experimental

- Fix host authority: allow the world host even when Net.active is true; keep guests blocked.
- Preserve normal pickup logic, original deadline and billing.
- Log each eligibility status change in the order UI so any hidden button has a diagnostic reason.
- Set game_version to 0.6904 (reported in the user's log).
- Confirmed v0.1.0 replacements were active; new fix tested in a simulated host/guest harness, in-game confirmation pending.

# 0.1.0 Experimental

- Add Call Customer on ready, unpaid, off-site-customer workshop orders.
- Schedule return three in-game minutes ahead without changing the promised deadline.
- Display early appointment on the order clipboard; prevent repeat calls and delays to earlier appointments.
- Use vanilla customer-return and collection logic; never pay or delete the car directly.
- Save the appointment on the job entry; clear it if repair reopens.
- Solo career only, tutorial hold and team-owned cars excluded.
- Target LIMP MODE 0.6903; experimental, live testing pending.
