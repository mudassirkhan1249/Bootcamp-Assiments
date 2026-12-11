// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { AggregatorV3Interface } from "../PriceConverter.sol";

contract MockV3Aggregator is AggregatorV3Interface {
    uint8 private immutable feedDecimals;

    int256 private currentAnswer;

    uint256 private updatedAt;

    constructor(uint8 decimals_, int256 initialAnswer) {
        feedDecimals = decimals_;
        currentAnswer = initialAnswer;
        updatedAt = block.timestamp;
    }

    function decimals() external view override returns (uint8) {
        return feedDecimals;
    }

    function version() external pure override returns (uint256) {
        return 1;
    }

    function setPrice(int256 newAnswer) external {
        currentAnswer = newAnswer;
        updatedAt = block.timestamp;
    }

    function setUpdatedAt(uint256 timestamp) external {
        updatedAt = timestamp;
    }

    function latestRoundData()
        external
        view
        override
        returns (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt_,
            uint80 answeredInRound
        )
    {
        return (1, currentAnswer, updatedAt, updatedAt, 1);
    }
}
