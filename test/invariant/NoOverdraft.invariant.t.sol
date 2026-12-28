// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {MockPaymentRail} from "../../src/mocks/MockPaymentRail.sol";
import {RailHandler} from "./handlers/RailHandler.sol";

/// @title NoOverdraft invariant suite (skeleton)
/// @notice States P-01, P-02 and P-03 from docs/PROPERTIES.md against
/// the mock rail. In milestone 2 the same properties are pointed at
/// forks of the production Filecoin Pay and USDFC contracts.
contract NoOverdraftInvariantTest is Test {
    MockPaymentRail internal rail;
    RailHandler internal handler;
    address internal passive = address(0x9A5517E);
    uint256 internal constant PASSIVE_DEPOSIT = 1 ether;

    function setUp() public {
        rail = new MockPaymentRail();

        address[] memory actors = new address[](4);
        actors[0] = address(0xA11CE);
        actors[1] = address(0xB0B);
        actors[2] = address(0xCA401);
        actors[3] = address(0xDA9E);
        handler = new RailHandler(rail, actors);

        // The passive depositor acts exactly once, here, and never again.
        vm.deal(passive, PASSIVE_DEPOSIT);
        vm.prank(passive);
        rail.deposit{value: PASSIVE_DEPOSIT}();

        targetContract(address(handler));
    }

    /// P-01: other actors' activity can never touch a passive balance.
    function invariant_passiveDepositorUntouchable() public view {
        assertEq(rail.balances(passive), PASSIVE_DEPOSIT);
    }

    /// P-02: total payouts never exceed total deposits.
    function invariant_payoutsNeverExceedDeposits() public view {
        assertLe(rail.totalWithdrawn(), rail.totalDeposited());
    }

    /// P-03: conservation. The contract's ether equals everything
    /// deposited minus everything withdrawn.
    function invariant_conservation() public view {
        assertEq(
            address(rail).balance,
            rail.totalDeposited() - rail.totalWithdrawn()
        );
    }
}
