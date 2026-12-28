// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MockPaymentRail} from "../../../src/mocks/MockPaymentRail.sol";

interface IVm {
    function deal(address account, uint256 amount) external;
    function prank(address account) external;
}

/// @title RailHandler
/// @notice Stateful multi-actor handler for the invariant suites.
/// One actor ("passive") deposits once in setUp and never acts again;
/// the invariant suite asserts their balance is untouchable (P-01).
contract RailHandler {
    IVm internal constant vm = IVm(address(uint160(uint256(keccak256("hevm cheat code")))));

    MockPaymentRail public rail;
    address[] public actors;
    uint256[] public railIds;

    constructor(MockPaymentRail _rail, address[] memory _actors) {
        rail = _rail;
        actors = _actors;
    }

    function _actor(uint256 seed) internal view returns (address) {
        return actors[seed % actors.length];
    }

    function deposit(uint256 actorSeed, uint256 amount) external {
        address actor = _actor(actorSeed);
        amount = 1 + (amount % 5 ether);
        vm.deal(actor, amount);
        vm.prank(actor);
        rail.deposit{value: amount}();
    }

    function createRail(uint256 actorSeed, uint256 payeeSeed, uint256 amount) external {
        address actor = _actor(actorSeed);
        uint256 balance = rail.balances(actor);
        if (balance == 0) return;
        amount = 1 + (amount % balance);
        vm.prank(actor);
        railIds.push(rail.createRail(_actor(payeeSeed), amount));
    }

    function settle(uint256 railSeed, uint256 amount) external {
        if (railIds.length == 0) return;
        uint256 railId = railIds[railSeed % railIds.length];
        (, , uint256 locked, uint256 settled, bool open) = rail.rails(railId);
        if (!open || settled >= locked) return;
        amount = 1 + (amount % (locked - settled));
        rail.settle(railId, amount);
    }

    function cancelRail(uint256 railSeed) external {
        if (railIds.length == 0) return;
        uint256 railId = railIds[railSeed % railIds.length];
        (address payer, , , , bool open) = rail.rails(railId);
        if (!open) return;
        vm.prank(payer);
        rail.cancelRail(railId);
    }

    function withdraw(uint256 actorSeed, uint256 amount) external {
        address actor = _actor(actorSeed);
        uint256 balance = rail.balances(actor);
        if (balance == 0) return;
        amount = 1 + (amount % balance);
        vm.prank(actor);
        rail.withdraw(amount);
    }
}
