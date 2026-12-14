// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {EIP191} from "../src/EIP191.sol";

contract EIP191Test is Test {
    EIP191 public eip191;

    uint256 private constant PRIVATE_KEY = 0xA11CE;

    address public signer;

    function setUp() public {
        eip191 = new EIP191();

        // Derive test signer from a test-only private key.
        signer = vm.addr(PRIVATE_KEY);
    }

    // Test 1: Generate Ethereum signed message hash
    function testGetEthSignedMessageHash() public view {
        bytes memory message = bytes("Hello");

        bytes32 expectedHash = keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n5", message));

        bytes32 actualHash = eip191.getEthSignedMessageHash(message);

        assertEq(actualHash, expectedHash);
    }

    // Test 2: Recover signer from signature
    function testRecoverSigner() public view {
        bytes memory message = bytes("Hello EIP-191");

        bytes32 messageHash = eip191.getEthSignedMessageHash(message);

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(PRIVATE_KEY, messageHash);

        bytes memory signature = abi.encodePacked(r, s, v);

        address recoveredSigner = eip191.recoverSigner(message, signature);

        assertEq(recoveredSigner, signer);
    }

    // Test 3: Verify valid signature
    function testVerifySignature() public view {
        bytes memory message = bytes("Verify my signature");

        bytes32 messageHash = eip191.getEthSignedMessageHash(message);

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(PRIVATE_KEY, messageHash);

        bytes memory signature = abi.encodePacked(r, s, v);

        bool isValid = eip191.verify(message, signature, signer);

        assertTrue(isValid);
    }

    // Test 4: Reject a tampered message
    function testTamperedMessage() public view {
        bytes memory originalMessage = bytes("Original message");

        bytes32 messageHash = eip191.getEthSignedMessageHash(originalMessage);

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(PRIVATE_KEY, messageHash);

        bytes memory signature = abi.encodePacked(r, s, v);

        bytes memory changedMessage = bytes("Changed message");

        bool isValid = eip191.verify(changedMessage, signature, signer);

        assertFalse(isValid);
    }

    // Test 5: Reject incorrect signer
    function testWrongSigner() public view {
        bytes memory message = bytes("Hello");

        bytes32 messageHash = eip191.getEthSignedMessageHash(message);

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(PRIVATE_KEY, messageHash);

        bytes memory signature = abi.encodePacked(r, s, v);

        address wrongSigner = address(0x1234);

        bool isValid = eip191.verify(message, signature, wrongSigner);

        assertFalse(isValid);
    }

    // Test 6: Reject invalid signature length
    function testInvalidSignatureLength() public {
        bytes memory message = bytes("Hello");
        bytes memory invalidSignature = new bytes(64);

        vm.expectPartialRevert(EIP191.InvalidSignatureLength.selector);

        eip191.recoverSigner(message, invalidSignature);
    }

    // Test 7: Reject invalid signature values
    function testInvalidSignature() public {
        bytes memory message = bytes("Hello");
        bytes memory invalidSignature = new bytes(65);

        vm.expectRevert(EIP191.InvalidSignature.selector);

        eip191.recoverSigner(message, invalidSignature);
    }
}
