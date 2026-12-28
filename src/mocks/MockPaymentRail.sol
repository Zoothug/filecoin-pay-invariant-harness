// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title MockPaymentRail
/// @notice Minimal payment rail used to prove the invariant harness logic
/// before it is wired to the production Filecoin Pay contracts.
/// It mirrors model/rail_model.py exactly, so the Python property tests
/// and the Foundry invariant suites state the same properties.
contract MockPaymentRail {
    struct Rail {
        address payer;
        address payee;
        uint256 locked;
        uint256 settled;
        bool open;
    }

    mapping(address => uint256) public balances;
    mapping(uint256 => Rail) public rails;
    uint256 public nextRailId;
    uint256 public totalDeposited;
    uint256 public totalWithdrawn;

    function deposit() external payable {
        require(msg.value > 0, "deposit must be positive");
        balances[msg.sender] += msg.value;
        totalDeposited += msg.value;
    }

    function withdraw(uint256 amount) external {
        require(amount > 0, "withdraw must be positive");
        require(balances[msg.sender] >= amount, "insufficient balance");
        balances[msg.sender] -= amount;
        totalWithdrawn += amount;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "transfer failed");
    }

    function createRail(address payee, uint256 amount) external returns (uint256 railId) {
        require(amount > 0, "rail amount must be positive");
        require(balances[msg.sender] >= amount, "insufficient balance to lock");
        balances[msg.sender] -= amount;
        railId = nextRailId++;
        rails[railId] = Rail(msg.sender, payee, amount, 0, true);
    }

    function settle(uint256 railId, uint256 amount) external {
        Rail storage rail = rails[railId];
        require(rail.open, "rail not open");
        require(amount > 0, "settle must be positive");
        require(rail.settled + amount <= rail.locked, "settlement exceeds locked amount");
        rail.settled += amount;
        balances[rail.payee] += amount;
    }

    function cancelRail(uint256 railId) external returns (uint256 refund) {
        Rail storage rail = rails[railId];
        require(rail.open, "rail not open");
        require(msg.sender == rail.payer, "only the payer can cancel");
        refund = rail.locked - rail.settled;
        rail.open = false;
        balances[rail.payer] += refund;
    }

    function lockedTotal() external view returns (uint256 total) {
        for (uint256 i = 0; i < nextRailId; i++) {
            if (rails[i].open) {
                total += rails[i].locked - rails[i].settled;
            }
        }
    }
}
