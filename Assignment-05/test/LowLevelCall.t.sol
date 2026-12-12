// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { Test } from "forge-std/Test.sol";

import { CallTarget } from "../src/CallTarget.sol";
import { LowLevelCall } from "../src/LowLevelCall.sol";
import { DelegateLogic } from "../src/DelegateLogic.sol";
import { DelegateCallExecutor } from "../src/DelegateCallExecutor.sol";

contract LowLevelCallTest is Test {
    CallTarget public target;
    LowLevelCall public lowLevelCall;

    DelegateLogic public logic;
    DelegateCallExecutor public executor;

    address public user = address(0x1234);

    function setUp() public {
        target = new CallTarget();
        lowLevelCall = new LowLevelCall();

        logic = new DelegateLogic();
        executor = new DelegateCallExecutor();

        vm.deal(address(this), 10 ether);
    }

    // Test 1: Low-level CALL
    function testLowLevelCall() public {
        (bool success, bytes memory data) =
            lowLevelCall.callSetNumber(address(target), 100);

        assertTrue(success);
        assertEq(target.number(), 100);

        uint256 returnedNumber = abi.decode(data, (uint256));

        assertEq(returnedNumber, 100);
        assertEq(target.lastCaller(), address(lowLevelCall));
    }

    // Test 2: STATICCALL
    function testStaticCall() public {
        target.setNumber(200);

        (bool success, uint256 result) =
            lowLevelCall.staticGetNumber(address(target));

        assertTrue(success);
        assertEq(result, 200);
    }

    // Test 3: Failed CALL
    function testCallFailure() public {
        (bool success, bytes memory data) =
            lowLevelCall.callFailingFunction(address(target));

        assertFalse(success);
        assertGt(data.length, 0);
    }

    // Test 4: ETH transfer
    function testEtherTransfer() public {
        uint256 amount = 1 ether;

        lowLevelCall.sendEther{ value: amount }(payable(address(target)));

        assertEq(target.receivedEther(), amount);
        assertEq(address(target).balance, amount);
    }

    // Test 5: DELEGATECALL
    function testDelegateCall() public {
        vm.prank(user);

        (bool success, bytes memory data) =
            executor.executeDelegateCall(address(logic), 500);

        assertTrue(success);

        assertEq(executor.number(), 500);
        assertEq(executor.owner(), user);

        // Original logic contract storage remains unchanged.
        assertEq(logic.number(), 0);
        assertEq(logic.owner(), address(0));

        assertEq(data.length, 0);
    }

    // Test 6: STATICCALL failure
    function testStaticCallFailure() public view {
        (bool success, uint256 result) =
            lowLevelCall.staticGetNumber(address(0x123456));

        assertFalse(success);
        assertEq(result, 0);
    }

    // Test 7: ETH transfer failure
    function testEtherTransferFailure() public {
        RejectEther receiver = new RejectEther();

        vm.expectPartialRevert(LowLevelCall.EtherTransferFailed.selector);

        lowLevelCall.sendEther{ value: 1 ether }(payable(address(receiver)));

        assertEq(address(lowLevelCall).balance, 0);
        assertEq(address(receiver).balance, 0);
    }
}

contract RejectEther {
    receive() external payable {
        revert("ETH rejected");
    }
}
