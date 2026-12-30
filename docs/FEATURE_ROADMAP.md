# Feature roadmap

Proposals only. None is approved. Draft autosave and detail/edit are part of release readiness; the rest come after release.

Size: S is one small change, M touches several files, L is a new subsystem.

| ID | Feature | Problem it solves | Value | Size | Depends on | Risk | Priority |
|---|---|---|---|---|---|---|---|
| B4 | Observation detail and edit | Entries cannot be reviewed or corrected | Data quality | M | B1 | Edit conflicts | P1 |
| D1 | Draft autosave | An interrupted entry is lost | Trust | S | B1 | Stale drafts | P1 |
| D2 | Automatic background sync | Users must remember to sync | Fewer lost or late uploads | L | B6 | Battery, OS limits | P2 |
| D3 | CSV or GeoJSON export | Researchers need data in their own tools | Adoption | M | B1 | Exposes locations | P2 |
| D4 | Map of observations | Coverage and gaps are invisible | Better field planning | M | B2, map package | Offline tiles are costly | P2 |
| D5 | Project-specific form templates | Each study measures different things | Main differentiator | L | Backend schema | Complex migrations | P2 |
| D6 | Voice notes | Typing with gloves is hard | Faster capture | M | B1, recorder package | Storage size | P3 |
| D7 | Team roles and review | No lab-wide workflow | Paid plans | L | B5, B6 | Scope growth | P3 |
