// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {MyNFT} from "../src/MyNFT.sol";

contract MyNFTTest is Test {
    MyNFT public nft;

    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    function setUp() public {
        nft = new MyNFT("My NFT Collection", "MNFT", "ipfs://example/");
    }

    function testNFTName() public view {
        assertEq(nft.name(), "My NFT Collection");
    }

    function testNFTSymbol() public view {
        assertEq(nft.symbol(), "MNFT");
    }

    function testMintNFT() public {
        nft.mintNFT(alice);

        assertEq(nft.ownerOf(1), alice);
        assertEq(nft.balanceOf(alice), 1);
    }

    function testTokenIdIncrements() public {
        nft.mintNFT(alice);
        nft.mintNFT(bob);

        assertEq(nft.ownerOf(1), alice);
        assertEq(nft.ownerOf(2), bob);
        assertEq(nft.nextTokenId(), 3);
    }

    function testOnlyOwnerCanMint() public {
        vm.prank(alice);
        vm.expectRevert();

        nft.mintNFT(alice);
    }

    function testTransferNFT() public {
        nft.mintNFT(alice);

        vm.prank(alice);
        nft.transferFrom(alice, bob, 1);

        assertEq(nft.ownerOf(1), bob);
    }

    function testApproveAndTransferNFT() public {
        nft.mintNFT(alice);

        vm.prank(alice);
        nft.approve(bob, 1);

        assertEq(nft.getApproved(1), bob);

        vm.prank(bob);
        nft.transferFrom(alice, bob, 1);

        assertEq(nft.ownerOf(1), bob);
    }

    function testTokenURI() public {
        nft.mintNFT(alice);

        assertEq(nft.tokenURI(1), "ipfs://example/1");
    }

    function testSetBaseURI() public {
        nft.setBaseURI("ipfs://new-metadata/");

        nft.mintNFT(alice);

        assertEq(nft.tokenURI(1), "ipfs://new-metadata/1");
    }
}
