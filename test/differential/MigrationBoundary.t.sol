// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {MockPaymentRail} from "../../src/mocks/MockPaymentRail.sol";

/// @title Migration-boundary differential tests (skeleton)
/// @notice P-06: the same economic scenario run against Filecoin Pay
/// v1 and v2 must produce the same user-visible outcome, or the
/// difference must be documented as intended.
///
/// This skeleton runs the scenario against two mock instances to prove
/// the differential shape. In milestone 3 the two sides become forks
/// of the real v1 and v2 deployments, and every divergence found is
/// either a finding or a documented intended difference.
contract MigrationBoundaryTest is Test {
    MockPaymentRail internal v1;
    MockPaymentRail internal v2;

    address internal payer = address(0xA11CE);
    address internal payee = address(0xB0B);

    function setUp() public {
        v1 = new MockPaymentRail();
        v2 = new MockPaymentRail();
    }

    function _scenario(MockPaymentRail rail) internal returns (uint256 payerEnd, uint256 payeeEnd) {
        vm.deal(payer, 10 ether);
        vm.prank(payer);
        rail.deposit{value: 10 ether}();

        vm.prank(payer);
        uint256 railId = rail.createRail(payee, 4 ether);

        rail.settle(railId, 1.5 ether);

        vm.prank(payer);
        rail.cancelRail(railId);

        payerEnd = rail.balances(payer);
        payeeEnd = rail.balances(payee);
    }

    function test_sameScenarioSameOutcome() public {
        (uint256 payerV1, uint256 payeeV1) = _scenario(v1);
        (uint256 payerV2, uint256 payeeV2) = _scenario(v2);
        assertEq(payerV1, payerV2, "payer outcome diverged across versions");
        assertEq(payeeV1, payeeV2, "payee outcome diverged across versions");
    }
}
