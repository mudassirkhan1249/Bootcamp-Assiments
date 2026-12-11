// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { Test } from "forge-std/Test.sol";

import { FundMe } from "../src/FundMe.sol";

import { MockV3Aggregator } from "../src/mocks/MockV3Aggregator.sol";

contract FundMeTest is Test {
    FundMe fundMe;

    MockV3Aggregator mockPriceFeed;

    address USER = makeAddr("user");

    address USER_TWO = makeAddr("userTwo");

    address ATTACKER = makeAddr("attacker");

    uint256 constant STARTING_BALANCE = 10 ether;

    uint256 constant SEND_VALUE = 0.01 ether;

    receive() external payable { }

    function setUp() public {
        mockPriceFeed = new MockV3Aggregator(8, 2000e8);

        fundMe = new FundMe(address(mockPriceFeed));

        vm.deal(USER, STARTING_BALANCE);

        vm.deal(USER_TWO, STARTING_BALANCE);
    }

    function testOwnerIsSetCorrectly() public view {
        assertEq(fundMe.getOwner(), address(this));
    }

    function testMinimumFundingIsFiveDollars() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testCannotFundBelowMinimum() public {
        vm.startPrank(USER);

        vm.expectRevert(FundMe.FundMe__MinimumUsdNotMet.selector);

        fundMe.fund{ value: 0.001 ether }();

        vm.stopPrank();
    }

    function testUserCanFund() public {
        vm.prank(USER);

        fundMe.fund{ value: SEND_VALUE }();

        assertEq(fundMe.addressToAmountFunded(USER), SEND_VALUE);

        assertEq(fundMe.getBalance(), SEND_VALUE);
    }

    function testMultipleFunders() public {
        vm.prank(USER);

        fundMe.fund{ value: SEND_VALUE }();

        vm.prank(USER_TWO);

        fundMe.fund{ value: SEND_VALUE }();

        assertEq(fundMe.getFunderCount(), 2);
    }

    function testNonOwnerCannotWithdraw() public {
        vm.prank(USER);

        fundMe.fund{ value: SEND_VALUE }();

        vm.prank(ATTACKER);

        vm.expectRevert(FundMe.FundMe__NotOwner.selector);

        fundMe.withdraw();
    }

    function testOwnerCanWithdraw() public {
        vm.prank(USER);

        fundMe.fund{ value: SEND_VALUE }();

        uint256 initialBalance = address(this).balance;

        fundMe.withdraw();

        assertEq(fundMe.getBalance(), 0);

        assertEq(address(this).balance, initialBalance + SEND_VALUE);
    }

    function testWithdrawResetsFunderRecords() public {
        vm.prank(USER);

        fundMe.fund{ value: SEND_VALUE }();

        fundMe.withdraw();

        assertEq(fundMe.addressToAmountFunded(USER), 0);

        assertEq(fundMe.getFunderCount(), 0);
    }

    function testPriceFeedVersion() public view {
        assertEq(fundMe.getPriceFeedVersion(), 1);
    }
}
