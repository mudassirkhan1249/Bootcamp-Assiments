// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { PriceConverter, AggregatorV3Interface } from "./PriceConverter.sol";

contract FundMe {
    using PriceConverter for uint256;

    uint256 public constant MINIMUM_USD = 5e18;

    address public immutable i_owner;

    AggregatorV3Interface public immutable i_priceFeed;

    mapping(address => uint256) public addressToAmountFunded;

    address[] public funders;

    bool private locked;

    error FundMe__NotOwner();
    error FundMe__MinimumUsdNotMet();
    error FundMe__TransferFailed();
    error FundMe__ReentrantCall();
    error FundMe__NothingToWithdraw();
    error FundMe__InvalidPriceFeedAddress();

    event Funded(address indexed funder, uint256 amount);

    event Withdrawn(address indexed owner, uint256 amount);

    modifier onlyOwner() {
        if (msg.sender != i_owner) {
            revert FundMe__NotOwner();
        }

        _;
    }

    modifier nonReentrant() {
        if (locked) {
            revert FundMe__ReentrantCall();
        }

        locked = true;

        _;

        locked = false;
    }

    constructor(address priceFeedAddress) {
        if (priceFeedAddress == address(0)) {
            revert FundMe__InvalidPriceFeedAddress();
        }

        i_owner = msg.sender;

        i_priceFeed = AggregatorV3Interface(priceFeedAddress);
    }

    function fund() public payable {
        uint256 usdValue = msg.value.getConversionRate(i_priceFeed);

        if (usdValue < MINIMUM_USD) {
            revert FundMe__MinimumUsdNotMet();
        }

        if (addressToAmountFunded[msg.sender] == 0) {
            funders.push(msg.sender);
        }

        addressToAmountFunded[msg.sender] += msg.value;

        emit Funded(msg.sender, msg.value);
    }

    receive() external payable {
        fund();
    }

    function withdraw() external onlyOwner nonReentrant {
        uint256 amount = address(this).balance;

        if (amount == 0) {
            revert FundMe__NothingToWithdraw();
        }

        uint256 funderCount = funders.length;

        for (uint256 i = 0; i < funderCount; i++) {
            address funder = funders[i];

            addressToAmountFunded[funder] = 0;
        }

        delete funders;

        (bool success,) = payable(i_owner).call{ value: amount }("");

        if (!success) {
            revert FundMe__TransferFailed();
        }

        emit Withdrawn(i_owner, amount);
    }

    function getOwner() external view returns (address) {
        return i_owner;
    }

    function getFunder(uint256 index) external view returns (address) {
        return funders[index];
    }

    function getFunderCount() external view returns (uint256) {
        return funders.length;
    }

    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }

    function getPriceFeedVersion() external view returns (uint256) {
        return i_priceFeed.version();
    }
}
