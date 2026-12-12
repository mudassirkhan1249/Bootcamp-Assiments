// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract DelegateLogic {
    // Storage slot 0
    uint256 public number;

    // Storage slot 1
    address public owner;

    function setNumber(uint256 newNumber) external {
        number = newNumber;
        owner = msg.sender;
    }
}
