// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {WrappedEther} from "../src/WrappedEther.sol";

contract WrappedEtherTest is Test {
    WrappedEther public weth;

    address public user = address(0x1234);
    address public receiver = address(0x5678);
    address public spender = address(0x9999);

    // Allow this test contract to receive ETH during withdrawal.
    receive() external payable {}

    function setUp() public {
        weth = new WrappedEther();

        vm.deal(address(this), 100 ether);
        vm.deal(user, 10 ether);
    }

    // Test 1: Deposit ETH and receive WETH
    function testDeposit() public {
        uint256 amount = 1 ether;

        weth.deposit{value: amount}();

        assertEq(weth.balanceOf(address(this)), amount);
        assertEq(weth.totalSupply(), amount);
        assertEq(address(weth).balance, amount);
    }

    // Test 2: Receive ETH directly
    function testReceiveEther() public {
        uint256 amount = 2 ether;

        (bool success,) = address(weth).call{value: amount}("");

        assertTrue(success);
        assertEq(weth.balanceOf(address(this)), amount);
        assertEq(weth.totalSupply(), amount);
    }

    // Test 3: Withdraw ETH
    function testWithdraw() public {
        uint256 amount = 1 ether;

        weth.deposit{value: amount}();

        uint256 initialBalance = address(this).balance;

        weth.withdraw(amount);

        assertEq(weth.balanceOf(address(this)), 0);
        assertEq(weth.totalSupply(), 0);
        assertEq(address(this).balance, initialBalance + amount);
        assertEq(address(weth).balance, 0);
    }

    // Test 4: Transfer WETH
    function testTransfer() public {
        uint256 amount = 1 ether;

        weth.deposit{value: amount}();

        bool success = weth.transfer(receiver, amount);

        assertTrue(success);
        assertEq(weth.balanceOf(address(this)), 0);
        assertEq(weth.balanceOf(receiver), amount);
    }

    // Test 5: Approve spender
    function testApprove() public {
        uint256 amount = 2 ether;

        bool success = weth.approve(spender, amount);

        assertTrue(success);
        assertEq(weth.allowance(address(this), spender), amount);
    }

    // Test 6: Transfer using allowance
    function testTransferFrom() public {
        uint256 amount = 1 ether;

        weth.deposit{value: amount}();
        weth.approve(spender, amount);

        vm.prank(spender);

        bool success = weth.transferFrom(address(this), receiver, amount);

        assertTrue(success);
        assertEq(weth.balanceOf(receiver), amount);
        assertEq(weth.balanceOf(address(this)), 0);
        assertEq(weth.allowance(address(this), spender), 0);
    }

    // Test 7: Reject withdrawal with insufficient balance
    function testInsufficientBalance() public {
        vm.expectPartialRevert(WrappedEther.InsufficientBalance.selector);

        weth.withdraw(1 ether);
    }

    // Test 8: Reject transferFrom without sufficient allowance
    function testInsufficientAllowance() public {
        uint256 amount = 1 ether;

        weth.deposit{value: amount}();

        vm.prank(spender);

        vm.expectPartialRevert(WrappedEther.InsufficientAllowance.selector);

        weth.transferFrom(address(this), receiver, amount);
    }
}
