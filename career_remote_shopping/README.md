# Career Remote Shopping v0.3.0 Experimental

For LIMP MODE game version 0.6904. Solo Career host only. Free. Replaces v0.2.2; do not run both.

## Install
Extract the career_remote_shopping folder to the game's local mods directory using the same procedure as v0.2.2. Remove the previous copy rather than keeping duplicate mod IDs. Enable the mod and restart the game twice if the script loader requires recompilation. Back up your career saves before testing.

## Use
Open the in-game PC and choose Shopping in its sidebar.
- All stores is the default; choose a particular vendor, category, or search term to narrow results.
- Vehicle: all models, owned cars by name/UID, or models with active jobs. Compatibility is based on the native item vehicle/class binding; universal items are also shown.
- Job: all accepted unfinished house/workshop orders or a specific customer order. Selecting a job automatically selects its model and sorts needed items first. For an owned car, its own workshop order is used when present.
- Sort: Name A–Z, price ascending/descending, store, needed first, needed only, missing only, cheapest per item, or missing–cheapest. Lowest-price offers may tie. Comparison is over eligible local NPC offers; a store filter can hide a cheaper seller elsewhere.
- Each offer shows the seller, price, player inventory count, and estimated required/missing job quantity when applicable. Use Refresh after changing parts, diagnoses, jobs, or stock. The count tooltip identifies required items with no eligible local offer.
- Enter the quantity and use Add to cart or Buy now. Cart allows +/− and Remove. Checkout shows the total and checks available spending funds. The native transaction is sent individually per offer unit, and only confirmed cart quantities are removed. Items go straight to the player inventory. A failed transaction stops the queue and leaves unpurchased cart entries intact; stop after current is available.
- No automatic delivery, no free items, no vehicle movement. NPC vendor goods are normally unlimited; player-operated shelf stores, wholesale counters, fuel pumps and weapon purchases are not included. A greyed-out item or starred price is not an executable offer.

## Estimates and safety
Required quantities are derived from revealed accepted orders and selected diagnostic work, not hidden faults. Finished orders and undisclosed complaints are skipped. Unselected diagnosis choices are not predicted. For cars not loaded in the world, completed work cannot always be detected. Missing counts subtract player inventory once and each associated workshop chest once; they are estimates, not reservations. Used-part substitutions, already reserved staff materials, and repair-versus-replace alternatives may differ from the native mechanic's choices. Choosing an owned car without an active order gives compatibility browsing, not an undiscovered damage scan.

A cart stays in memory while the DeskMaster hub remains loaded; it is not saved to disk. Up to 50 offer units per checkout, 80 catalogue rows rendered per page. The catalogue is rebuilt on refresh; very large modded catalogues may take time. Player town and vendor offer are checked on every purchase, including the v0.2.2 rule for identical location-neutral offers. Same-town NPC retail only. No protected script modifications, no position spoofing.

Do not exit the game or save during a pending native request. If a reply is lost, do not retry blindly: inspect inventory/balance first. The mod intentionally does not retry uncertain transactions. Stop after current cannot undo a confirmed purchase.

## Verification
Reviewed against the supplied 0.6904 game scripts. Godot 4.8 isolated mock harness validated script compilation, combined two-vendor offers and distinct native vendor IDs, job selection, hidden/finished-job exclusion, need/missing and cheapest calculations, cart quantity and view, partial checkout/refusal rollback, retry of remaining cart entry, stale quote rejection, insufficient funds, and cancellation. This does NOT establish that the game loader, actual PC layout, or real bank/inventory integration works on your installation.

Suggested in-game tests: open Shopping, inspect all stores and select a known repair order; confirm the repair part and price; add one cheap item from each of two stores; check out and verify inventory and account balance; then try insufficient space and confirm remaining cart entries survive. Look for [CRS 0.3.0] and [CRS] native purchase verdict in godot.log.
