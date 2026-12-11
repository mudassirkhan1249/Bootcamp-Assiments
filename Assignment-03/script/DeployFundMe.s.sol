// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { Script } from "forge-std/Script.sol";
import { FundMe } from "../src/FundMe.sol";

contract DeployFundMe is Script {
    function run() external returns (FundMe) {
        address priceFeed = vm.envAddress("ETH_USD_PRICE_FEED");

        vm.startBroadcast();

        FundMe fundMe = new FundMe(priceFeed);

        vm.stopBroadcast();

        return fundMe;
    }
}
