import random
import unittest

from rail_model import PaymentRail, RailError


class TestProperties(unittest.TestCase):
    def test_passive_depositor_always_withdraws_in_full(self):
        """P-01: other actors' activity cannot touch a passive balance."""
        rng = random.Random(20261229)
        for _ in range(200):
            rail = PaymentRail()
            rail.deposit("passive", 1_000)
            actors = ["alice", "bob", "carol", "dave"]
            for a in actors:
                rail.deposit(a, rng.randint(1, 5_000))
            open_rails = []
            for _ in range(300):
                action = rng.choice(["deposit", "rail", "settle", "cancel", "withdraw"])
                actor = rng.choice(actors)
                try:
                    if action == "deposit":
                        rail.deposit(actor, rng.randint(1, 1_000))
                    elif action == "rail":
                        open_rails.append(
                            rail.create_rail(actor, rng.choice(actors), rng.randint(1, 500))
                        )
                    elif action == "settle" and open_rails:
                        rail.settle(rng.choice(open_rails), rng.randint(1, 500))
                    elif action == "cancel" and open_rails:
                        rail.cancel_rail(rng.choice(open_rails), actor)
                    elif action == "withdraw":
                        rail.withdraw(actor, rng.randint(1, 500))
                except RailError:
                    pass
                rail.check_invariants()
            # The passive depositor never acted; full balance must remain.
            self.assertEqual(rail.balances["passive"], 1_000)
            rail.withdraw("passive", 1_000)
            rail.check_invariants()

    def test_rail_never_settles_more_than_locked(self):
        """P-05, including across partial settlements."""
        rail = PaymentRail()
        rail.deposit("alice", 100)
        rail_id = rail.create_rail("alice", "bob", 60)
        rail.settle(rail_id, 25)
        rail.settle(rail_id, 35)
        with self.assertRaises(RailError):
            rail.settle(rail_id, 1)
        rail.check_invariants()

    def test_only_payer_can_cancel(self):
        """P-04 authorisation bound."""
        rail = PaymentRail()
        rail.deposit("alice", 100)
        rail_id = rail.create_rail("alice", "bob", 60)
        with self.assertRaises(RailError):
            rail.cancel_rail(rail_id, "bob")
        self.assertEqual(rail.cancel_rail(rail_id, "alice"), 60)
        rail.check_invariants()

    def test_boundary_amounts(self):
        """P-10 boundary values at the model level."""
        rail = PaymentRail()
        with self.assertRaises(RailError):
            rail.deposit("alice", 0)
        rail.deposit("alice", 1)
        with self.assertRaises(RailError):
            rail.withdraw("alice", 2)
        rail.withdraw("alice", 1)
        self.assertEqual(rail.balances["alice"], 0)
        rail.check_invariants()


if __name__ == "__main__":
    unittest.main()
