// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title IFilecoinPay (stub)
/// @notice Placeholder interface. In milestone 1 this is replaced with
/// the real Filecoin Pay v1 and v2 interfaces taken from the deployed
/// contracts, and the handlers are pointed at forks of the live
/// deployments. Nothing in this skeleton claims production coverage.
interface IFilecoinPay {
    function deposit(address token, uint256 amount) external;
    function withdraw(address token, uint256 amount) external;
    function balanceOf(address account, address token) external view returns (uint256);
}
