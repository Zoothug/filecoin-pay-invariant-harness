# Named properties

Every property has a name, a plain-language statement, the loss it
prevents, and the suite that exercises it. A property is only claimed
as covered when its suite runs green in CI with published run counts.

| ID | Property | Loss prevented | Suite |
|---|---|---|---|
| P-01 | A passive depositor can always withdraw their full balance, regardless of other actors' deposits, rails, settlements and cancellations. | Silent confiscation of idle funds | `test/invariant/NoOverdraft.invariant.t.sol`, `model/` |
| P-02 | Total payouts never exceed total deposits, per rail and in aggregate. | Insolvency, overdraft | `test/invariant/NoOverdraft.invariant.t.sol`, `model/` |
| P-03 | Funds are conserved across deposit, lock, settle, refund and withdraw: no sequence creates or destroys value. | Accounting drift, mint/burn bugs | `test/invariant/NoOverdraft.invariant.t.sol`, `model/` |
| P-04 | No actor can settle, cancel or redirect another actor's rail without authorisation. | Theft by unauthorised settlement | Handler authorisation cases, milestone 2 |
| P-05 | A rail can never settle more than was locked into it, including after partial settlements. | Double-settlement | `model/`, milestone 2 |
| P-06 | The same economic scenario on Filecoin Pay v1 and v2 produces the same user-visible outcome, or the difference is documented as intended. | Silent migration drift | `test/differential/MigrationBoundary.t.sol`, milestone 3 |
| P-07 | Epoch-boundary behaviour (30-second FEVM epochs) never lets a settlement execute early, late or twice across a boundary. | Timing theft, double payment | FEVM edge-case suite, milestone 3 |
| P-08 | Actor-address and native-FIL paths behave identically to their ERC-20 equivalents for the same scenario. | FEVM/EVM semantic drift | FEVM edge-case suite, milestone 3 |
| P-09 | USDFC accounting stays solvent under oracle state transitions (primary, fallback, stale, recovery mode). | Stablecoin insolvency | USDFC suite, milestone 2 |
| P-10 | Withdrawal solvency holds at the exact boundary values (zero, one wei, full balance, balance plus one). | Boundary overdraft | Symbolic checks, milestone 4 |

## Status

P-01, P-02, P-03 and P-05 are exercised today against the reference
model in `model/` and the mock rail. The rest are stated here so the
coverage map can track them; they are not claimed as covered until
their suites exist and run in CI.
