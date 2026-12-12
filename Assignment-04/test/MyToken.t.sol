// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../src/MyToken.sol";

contract MyTokenTest is Test {
    MyToken public token;

    address public owner = address(1);
    address public user1 = address(2);
    address public user2 = address(3);

    uint256 public constant INITIAL_SUPPLY = 1_000_000;
    uint256 public constant ONE_TOKEN = 10 ** 18;

    function setUp() public {
        vm.prank(owner);

        token = new MyToken("Demo Token", "DMT", INITIAL_SUPPLY);
    }

    // Test token name
    function testTokenName() public view {
        assertEq(token.name(), "Demo Token");
    }

    // Test token symbol
    function testTokenSymbol() public view {
        assertEq(token.symbol(), "DMT");
    }

    // Test decimals
    function testTokenDecimals() public view {
        assertEq(token.decimals(), 18);
    }

    // Test initial supply
    function testInitialSupply() public view {
        assertEq(token.totalSupply(), INITIAL_SUPPLY * ONE_TOKEN);
    }

    // Test owner balance
    function testOwnerBalance() public view {
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY * ONE_TOKEN);
    }

    // Test token transfer
    function testTransfer() public {
        vm.prank(owner);

        bool success = token.transfer(user1, 100 * ONE_TOKEN);

        assertTrue(success);

        assertEq(token.balanceOf(user1), 100 * ONE_TOKEN);
    }

    // Test insufficient balance
    function testCannotTransferMoreThanBalance() public {
        vm.prank(user1);

        vm.expectRevert("ERC20: insufficient balance");

        token.transfer(user2, ONE_TOKEN);
    }

    // Test approve
    function testApprove() public {
        vm.prank(owner);

        token.approve(user1, 500 * ONE_TOKEN);

        assertEq(token.allowance(owner, user1), 500 * ONE_TOKEN);
    }

    // Test transferFrom
    function testTransferFrom() public {
        vm.prank(owner);

        token.approve(user1, 200 * ONE_TOKEN);

        vm.prank(user1);

        token.transferFrom(owner, user2, 100 * ONE_TOKEN);

        assertEq(token.balanceOf(user2), 100 * ONE_TOKEN);

        assertEq(token.allowance(owner, user1), 100 * ONE_TOKEN);
    }

    // Test insufficient allowance
    function testCannotTransferWithoutApproval() public {
        vm.prank(user1);

        vm.expectRevert("ERC20: insufficient allowance");

        token.transferFrom(owner, user2, ONE_TOKEN);
    }

    // Test maximum allowance
    function testInfiniteAllowance() public {
        vm.prank(owner);

        token.approve(user1, type(uint256).max);

        vm.prank(user1);

        token.transferFrom(owner, user2, 100 * ONE_TOKEN);

        assertEq(token.allowance(owner, user1), type(uint256).max);
    }

    // Test zero address transfer
    function testCannotTransferToZeroAddress() public {
        vm.prank(owner);

        vm.expectRevert("ERC20: transfer to zero address");

        token.transfer(address(0), ONE_TOKEN);
    }

    // Test zero address approval
    function testCannotApproveZeroAddress() public {
        vm.prank(owner);

        vm.expectRevert("ERC20: approve to zero address");

        token.approve(address(0), ONE_TOKEN);
    }
}
