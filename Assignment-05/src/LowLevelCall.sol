// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract LowLevelCall {
    error EtherTransferFailed(bytes returnData);
    error ZeroAddress();

    event CallResult(bool success, bytes returnData);

    event EtherTransferResult(bool success, uint256 amount);

    // 1. Low-level CALL
    function callSetNumber(address target, uint256 newNumber)
        external
        returns (bool success, bytes memory returnData)
    {
        if (target == address(0)) {
            revert ZeroAddress();
        }

        (success, returnData) = target.call(
            abi.encodeWithSignature("setNumber(uint256)", newNumber)
        );

        emit CallResult(success, returnData);
    }

    // 2. LOW-LEVEL STATICCALL
    function staticGetNumber(address target)
        external
        view
        returns (bool success, uint256 result)
    {
        if (target == address(0)) {
            return (false, 0);
        }

        bytes memory returnData;

        (success, returnData) =
            target.staticcall(abi.encodeWithSignature("number()"));

        if (!success || returnData.length < 32) {
            return (false, 0);
        }

        result = abi.decode(returnData, (uint256));
    }

    // 3. CALL a function that reverts
    function callFailingFunction(address target)
        external
        returns (bool success, bytes memory returnData)
    {
        if (target == address(0)) {
            revert ZeroAddress();
        }

        (success, returnData) =
            target.call(abi.encodeWithSignature("alwaysRevert()"));

        emit CallResult(success, returnData);
    }

    // 4. ETH transfer using low-level CALL
    function sendEther(address payable target)
        external
        payable
        returns (bool success, bytes memory returnData)
    {
        if (target == address(0)) {
            revert ZeroAddress();
        }

        (success, returnData) = target.call{ value: msg.value }("");

        if (!success) {
            revert EtherTransferFailed(returnData);
        }

        emit EtherTransferResult(success, msg.value);
    }
}
