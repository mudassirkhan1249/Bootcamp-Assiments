
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../src/MultiSigWallet.sol";

contract MultiSigWalletTest is Test {

    MultiSigWallet wallet;

    address owner1 = address(0x1);
    address owner2 = address(0x2);
    address owner3 = address(0x3);

    address recipient = address(0x4);
    address outsider = address(0x5);

    function setUp() public {

        address[] memory owners = new address[](3);

        owners[0] = owner1;
        owners[1] = owner2;
        owners[2] = owner3;

        wallet = new MultiSigWallet(owners, 2);

        vm.deal(address(wallet), 10 ether);
    }

    function testWalletDeployment() public view {

        assertEq(wallet.requiredApprovals(), 2);

        assertTrue(wallet.isOwner(owner1));
        assertTrue(wallet.isOwner(owner2));
        assertTrue(wallet.isOwner(owner3));
    }

    function testTransactionProposal() public {

        vm.prank(owner1);

        wallet.submitTransaction(
            recipient,
            1 ether,
            ""
        );

        assertEq(wallet.getTransactionCount(), 1);

        MultiSigWallet.Transaction memory txn =
            wallet.getTransaction(0);

        assertEq(txn.confirmations, 1);
        assertTrue(wallet.isConfirmed(0, owner1));
    }

    function testCannotExecuteWithOneApproval() public {

        vm.prank(owner1);

        wallet.submitTransaction(
            recipient,
            1 ether,
            ""
        );

        vm.prank(owner1);

        vm.expectRevert("Not enough approvals");

        wallet.executeTransaction(0);
    }

    function testExecuteWithTwoApprovals() public {

        vm.prank(owner1);

        wallet.submitTransaction(
            recipient,
            1 ether,
            ""
        );

        vm.prank(owner2);

        wallet.confirmTransaction(0);

        uint256 beforeBalance = recipient.balance;

        vm.prank(owner1);

        wallet.executeTransaction(0);

        assertEq(recipient.balance, beforeBalance + 1 ether);

        MultiSigWallet.Transaction memory txn =
            wallet.getTransaction(0);

        assertTrue(txn.executed);
    }

    function testNonOwnerCannotSubmit() public {

        vm.prank(outsider);

        vm.expectRevert("Not an owner");

        wallet.submitTransaction(
            recipient,
            1 ether,
            ""
        );
    }

    function testRevokeConfirmation() public {

        vm.prank(owner1);

        wallet.submitTransaction(
            recipient,
            1 ether,
            ""
        );

        vm.prank(owner1);

        wallet.revokeConfirmation(0);

        MultiSigWallet.Transaction memory txn =
            wallet.getTransaction(0);

        assertEq(txn.confirmations, 0);
        assertFalse(wallet.isConfirmed(0, owner1));
    }
}
