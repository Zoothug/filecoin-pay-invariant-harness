# Coverage and gap map

Milestone 1 deliverable. This file starts as a template; during the
grant it is filled in from the existing Solstice, USDFC and Filecoin
Pay harnesses, property by property.

## Method

For each existing harness, record:

1. Which named properties (see `PROPERTIES.md`) it asserts.
2. Which properties it only exercises without asserting.
3. Which properties it does not cover at all.
4. The actor model: single actor, multi-actor, or adversarial.
5. The environment: EVM assumptions or FEVM-faithful (epochs, actor
   addressing, precompiles, gas).

Effort is spent only in the gaps. Anything already asserted by FF
Security's harnesses is not duplicated.

## Map (to be completed in milestone 1)

| System | Existing harness | Properties asserted | Properties exercised only | Gaps this work targets |
|---|---|---|---|---|
| Solstice | TBD | TBD | TBD | TBD |
| USDFC | TBD | TBD | TBD | P-09 oracle-state solvency |
| Filecoin Pay v1 | TBD | TBD | TBD | P-01, P-02, P-05 |
| Filecoin Pay v2 | TBD | TBD | TBD | P-01, P-02, P-05, P-06 |

## Honesty rule

A cell says TBD until it has been read in the actual harness source.
No coverage is claimed from documentation alone.
