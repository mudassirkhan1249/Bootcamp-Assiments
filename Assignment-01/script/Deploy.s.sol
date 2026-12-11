
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../src/MultiSigWallet.sol";

contract Deploy is Script {

    function run() external {

        address[] memory owners = new address[](3);

        owners[0] = vm.envAddress("OWNER_1");
        owners[1] = vm.envAddress("OWNER_2");
        owners[2] = vm.envAddress("OWNER_3");

        uint256 threshold = 2;

        vm.startBroadcast();

        MultiSigWallet wallet = new MultiSigWallet(
            owners,
            threshold
        );

        vm.stopBroadcast();

        console2.log(
            "Multisig Wallet deployed at:",
            address(wallet)
        );

        console2.log(
            "Required approvals:",
            threshold
        );
    }
}
