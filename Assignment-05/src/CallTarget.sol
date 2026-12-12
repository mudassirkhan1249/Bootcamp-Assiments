// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract CallTarget {
    uint256 public number;
    address public lastCaller;
    uint256 public receivedEther;

    event NumberUpdated(uint256 newNumber, address indexed caller);

    function setNumber(uint256 newNumber) external returns (uint256) {
        number = newNumber;
        lastCaller = msg.sender;

        emit NumberUpdated(newNumber, msg.sender);

        return number;
    }

    function getMessage() external pure returns (string memory) {
        return "Hello from CallTarget";
    }

    function alwaysRevert() external pure {
        revert("Target function reverted");
    }

    receive() external payable {
        receivedEther += msg.value;
    }
}
