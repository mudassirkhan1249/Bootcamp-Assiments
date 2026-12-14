// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract EIP191 {
    error InvalidSignatureLength(uint256 length);
    error InvalidSignature();

    // Maximum allowed value for the ECDSA s parameter.
    uint256 private constant SECP256K1_HALF_ORDER = 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF5D576E7357A4501DDFE92F46681B20A0;

    // 1. Generate Ethereum Signed Message Hash
    function getEthSignedMessageHash(bytes memory message) public pure returns (bytes32) {
        return keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n", uintToString(message.length), message));
    }

    // 2. Recover signer from signature
    function recoverSigner(bytes memory message, bytes memory signature) public pure returns (address) {
        if (signature.length != 65) {
            revert InvalidSignatureLength(signature.length);
        }

        bytes32 r;
        bytes32 s;
        uint8 v;

        // Extract r, s and v from the signature.
        assembly {
            r := mload(add(signature, 0x20))
            s := mload(add(signature, 0x40))
            v := byte(0, mload(add(signature, 0x60)))
        }

        // Normalize v.
        if (v < 27) {
            v += 27;
        }

        if (v != 27 && v != 28) {
            revert InvalidSignature();
        }

        // Reject invalid and malleable signatures.
        if (r == bytes32(0) || s == bytes32(0) || uint256(s) > SECP256K1_HALF_ORDER) {
            revert InvalidSignature();
        }

        bytes32 messageHash = getEthSignedMessageHash(message);

        address signer = ecrecover(messageHash, v, r, s);

        if (signer == address(0)) {
            revert InvalidSignature();
        }

        return signer;
    }

    // 3. Verify signature against expected signer
    function verify(bytes memory message, bytes memory signature, address expectedSigner) external pure returns (bool) {
        address recoveredSigner = recoverSigner(message, signature);

        return recoveredSigner == expectedSigner;
    }

    // 4. Convert uint256 into decimal string.
    function uintToString(uint256 value) internal pure returns (string memory) {
        if (value == 0) {
            return "0";
        }

        uint256 temp = value;
        uint256 digits;

        while (temp != 0) {
            digits++;
            temp /= 10;
        }

        bytes memory buffer = new bytes(digits);

        while (value != 0) {
            digits--;
            buffer[digits] = bytes1(uint8(48 + (value % 10)));
            value /= 10;
        }

        return string(buffer);
    }
}
