# Mod design

Target game 0.6904, Godot 4.7. Free independent mods; never redistribute proprietary game archives or modify original game files. Use permitted script replacements and native transactions; do not replace protected banking/authority scripts. Keep stable folder IDs. Back up saves and test solo host first.

## Modules
- Job Manager: breakdown toggle and diagnostics, separate native house customer setting; preserve accepted jobs.
- Teleport: verified destinations, starter home in Coms Camdem (-517.5, 0.12, 124); test new locations.
- Remote Garage: registry-only relocation of eligible stationary owned live cars to native garage spot; normal storage and retrieval fees; explicit refusal restores position; unloaded cars unsupported.
- 24/7 Customers: global business-hours override, also affects employees, sales and pickups.
- Customer Call: three-minute early pickup for finished jobs; automatic one-time and manual +24h extensions. Persist marker per job; synchronize cw_want_h and accepted-job expiration tracking; exclude roadside jobs and already returning customers.
- Remote Shopping: DeskMaster catalog and native retail transactions directly into inventory. Empty player town may permit location-neutral matching offers only; no location spoofing. v0.3.0 combines catalogs, cart, quantities, sequential checkout, vehicle/job filters, known missing parts and price comparisons. Stop on failure and retain unpurchased items. Do not reveal undiagnosed faults.

## Development workflow
Commit every build, including experimental and failed builds, with exact source, version, changelog, design notes and handoff updates. Stable status requires live user testing. Preserve previous working versions through Git history. Record evidence and limitations; verify branch head after writing.
