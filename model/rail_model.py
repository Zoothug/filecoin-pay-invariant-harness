"""Reference model of a payment rail, used to state and exercise the
no-overdraft properties before the Foundry suites are wired to the
production Filecoin Pay contracts.

Properties exercised here (see docs/PROPERTIES.md):
  P-01 passive depositor can always withdraw in full
  P-02 total payouts never exceed total deposits
  P-03 conservation of funds across every operation
  P-05 a rail never settles more than was locked into it
"""


class RailError(Exception):
    pass


class PaymentRail:
    def __init__(self):
        self.balances = {}          # actor -> withdrawable balance
        self.rails = {}             # rail_id -> dict(payer, payee, locked, settled)
        self.total_deposited = 0
        self.total_withdrawn = 0
        self._next_rail = 0

    def deposit(self, actor, amount):
        if amount <= 0:
            raise RailError("deposit must be positive")
        self.balances[actor] = self.balances.get(actor, 0) + amount
        self.total_deposited += amount

    def withdraw(self, actor, amount):
        if amount <= 0:
            raise RailError("withdraw must be positive")
        if self.balances.get(actor, 0) < amount:
            raise RailError("insufficient balance")
        self.balances[actor] -= amount
        self.total_withdrawn += amount

    def create_rail(self, payer, payee, amount):
        if amount <= 0:
            raise RailError("rail amount must be positive")
        if self.balances.get(payer, 0) < amount:
            raise RailError("insufficient balance to lock")
        self.balances[payer] -= amount
        rail_id = self._next_rail
        self._next_rail += 1
        self.rails[rail_id] = {
            "payer": payer,
            "payee": payee,
            "locked": amount,
            "settled": 0,
            "open": True,
        }
        return rail_id

    def settle(self, rail_id, amount):
        rail = self.rails.get(rail_id)
        if rail is None or not rail["open"]:
            raise RailError("rail not open")
        if amount <= 0:
            raise RailError("settle must be positive")
        if rail["settled"] + amount > rail["locked"]:
            raise RailError("settlement exceeds locked amount")  # P-05
        rail["settled"] += amount
        self.balances[rail["payee"]] = self.balances.get(rail["payee"], 0) + amount

    def cancel_rail(self, rail_id, caller):
        rail = self.rails.get(rail_id)
        if rail is None or not rail["open"]:
            raise RailError("rail not open")
        if caller != rail["payer"]:
            raise RailError("only the payer can cancel")  # P-04
        refund = rail["locked"] - rail["settled"]
        rail["open"] = False
        self.balances[rail["payer"]] = self.balances.get(rail["payer"], 0) + refund
        return refund

    def locked_total(self):
        return sum(r["locked"] - r["settled"] for r in self.rails.values() if r["open"])

    def check_invariants(self):
        # P-03 conservation: every deposited unit is either withdrawable,
        # locked in an open rail, or already withdrawn.
        held = sum(self.balances.values()) + self.locked_total()
        assert held + self.total_withdrawn == self.total_deposited, (
            f"conservation broken: held={held} withdrawn={self.total_withdrawn} "
            f"deposited={self.total_deposited}"
        )
        # P-02 payouts never exceed deposits.
        assert self.total_withdrawn <= self.total_deposited
        # No negative balances, ever.
        assert all(v >= 0 for v in self.balances.values())
