// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface AggregatorV3Interface {
    function decimals() external view returns (uint8);

    function version() external view returns (uint256);

    function latestRoundData()
        external
        view
        returns (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        );
}

library PriceConverter {
    uint256 internal constant MAX_PRICE_AGE = 3 hours;

    error PriceConverter__InvalidPrice();
    error PriceConverter__StalePrice();
    error PriceConverter__InvalidFeedDecimals();

    function getPrice(AggregatorV3Interface priceFeed)
        internal
        view
        returns (uint256)
    {
        (, int256 answer,, uint256 updatedAt,) = priceFeed.latestRoundData();

        if (answer <= 0) {
            revert PriceConverter__InvalidPrice();
        }

        if (updatedAt == 0 || updatedAt > block.timestamp) {
            revert PriceConverter__InvalidPrice();
        }

        if (block.timestamp - updatedAt > MAX_PRICE_AGE) {
            revert PriceConverter__StalePrice();
        }

        return uint256(answer);
    }

    function getConversionRate(
        uint256 ethAmount,
        AggregatorV3Interface priceFeed
    ) internal view returns (uint256) {
        uint256 ethPrice = getPrice(priceFeed);
        uint8 feedDecimals = priceFeed.decimals();

        if (feedDecimals > 18) {
            revert PriceConverter__InvalidFeedDecimals();
        }

        uint256 usdValue =
            (ethAmount * ethPrice) / (10 ** uint256(feedDecimals));

        return usdValue;
    }
}
