# Adversarial Invariant Testing for Filecoin Pay and USDFC

Independent, complementary security testing for Filecoin EVM deployments,
prepared for Filecoin PGF R&D RFP 1: Complementary Security Testing of
Filecoin EVM Deployments.

This repository is a **harness skeleton**. It states the properties that
must never break, provides a runnable reference model that exercises them
today, and lays out the Foundry invariant suites that will be pointed at
the real Solstice, USDFC and Filecoin Pay contracts during the grant.
It does not claim coverage of the production contracts yet; the coverage
map in `docs/COVERAGE-MAP.md` says plainly what is and is not covered.

## Angle

Most invariant suites assert solvency in aggregate. This one is built
around two narrower questions:

1. **No-overdraft:** a depositor who does nothing must never lose the
   ability to withdraw their full balance because of other actors'
   activity.
2. **Migration boundary:** the same economic scenario run against
   Filecoin Pay v1 and v2 must produce the same user-visible outcome,
   or the difference must be documented as intended.

## Layout

- `docs/PROPERTIES.md` — every named property, what it protects, and
  which suite will exercise it.
- `docs/COVERAGE-MAP.md` — existing-harness coverage map template and
  the gaps this work targets.
- `model/` — a dependency-free Python reference model of a payment rail
  with randomised property tests. Runs anywhere, no toolchain needed.
- `src/mocks/MockPaymentRail.sol` — a minimal rail used to prove the
  harness logic before it is wired to production contracts.
- `src/interfaces/` — interface stubs to be replaced with the real
  Filecoin Pay / USDFC interfaces in milestone 1.
- `test/invariant/` — Foundry stateful invariant suites and handlers.
- `test/differential/` — v1 versus v2 migration-boundary differential
  test skeleton.

## Run the reference model

```bash
python3 -m unittest discover -s model -v
```

## Run the Foundry suites

Requires [Foundry](https://book.getfoundry.sh/getting-started/installation).

```bash
forge install foundry-rs/forge-std
forge test -vv
```

## Disclosure

Findings, if any, follow responsible disclosure: private report to the
maintainers first, public disclosure only after a reasonable remediation
window. All testing runs against local forks, devnets and test
deployments. No mainnet exploitation, no user funds at risk.

## Licence

MIT. See `LICENSE`.
