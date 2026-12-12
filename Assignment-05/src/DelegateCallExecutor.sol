// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract DelegateCallExecutor {
    // Must match DelegateLogic storage layout
    uint256 public number;
    address public owner;

    event DelegateCallResult(bool success, bytes returnData);

    function executeDelegateCall(address logic, uint256 newNumber)
        external
        returns (bool success, bytes memory returnData)
    {
        (success, returnData) = logic.delegatecall(
            abi.encodeWithSignature("setNumber(uint256)", newNumber)
        );

        emit DelegateCallResult(success, returnData);
    }
}
