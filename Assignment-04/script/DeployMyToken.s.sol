
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {MyToken} from "../src/MyToken.sol";

contract DeployMyToken is Script {
    function run() external returns (MyToken) {
        string memory tokenName = vm.envString("TOKEN_NAME");
        string memory tokenSymbol = vm.envString("TOKEN_SYMBOL");

        uint256 initialSupply = vm.envUint("INITIAL_SUPPLY");

        vm.startBroadcast();

        MyToken token = new MyToken(
            tokenName,
            tokenSymbol,
            initialSupply
        );

        vm.stopBroadcast();

        return token;
    }
}
