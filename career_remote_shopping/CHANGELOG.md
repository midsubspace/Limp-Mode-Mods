# v0.3.0 Experimental
- All local NPC vendor catalogues in one browser; separate offers retain vendor identity.
- Supplemental native career and mod offers, store/category/search filters, vehicle model or owned-car selection, active job selection, and name/price/store/needed/missing/cheapest sorting.
- Revealed job parts and chosen diagnostic repair plans; player inventory and workshop chest quantities used in estimated missing counts. Unknown faults and unfinished diagnosis decisions excluded.
- Editable multi-store cart, quantities, buy now, live checkout total and available funds, native sequential requests, stop after current, rollback on refusal. Remaining cart lines survive partial checkout while the PC hub remains loaded.
- Page up to 80 catalogue entries at a time, cap checkout at 50 offer units, log aggregated unavailable reasons and native purchase verdicts.
- Preserves v0.2.2 host purchase validation. Source API review and Godot 4.8 mock test passed; live game not tested.

# v0.2.2 Experimental
- Allow native location-neutral offers when the player town is empty, only if identical to the selected shop offer.
- Retain native transaction validation and reject nonempty town mismatches.

# v0.2.1 Experimental
- Add eligibility diagnostics and disabled Buy tooltips; retain native validation.

# v0.2.0 Experimental
- Add same-town single-offer purchase confirmation, native bank request, inventory capacity and rollback.
- No protected script changes. Runtime untested.

# v0.1.2 Experimental
- Native DeskMaster styling, dedicated header, category filter, item icons where available, product cards and shop-specific diagnostics.
- Hide business header and tabs while browsing; restore on exit.
- Read-only; compile and runtime tests pending.

# v0.1.1 Experimental
- Fix undeclared CAREER_TEAM references in the DeskMaster replacement using an explicit script preload.
- No catalog behavior changes.
- In-game compilation pending.

# v0.1.0 Experimental
- Add DeskMaster Shopping rail button and read-only vendor browser.
- Native NPC trader catalog and price lookup, search and refresh.
- No purchasing or delivery yet.
