// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title MockChainlinkAggregator
 * @notice Mock Chainlink price feed for testing variable interest rates
 * @dev Simulates AggregatorV3Interface
 */
contract MockChainlinkAggregator {
    int256 private _price;
    uint8 private _decimals;
    uint80 private _roundId;
    string private _description;

    constructor(int256 initialPrice, uint8 decimals_, string memory description_) {
        _price = initialPrice;
        _decimals = decimals_;
        _roundId = 1;
        _description = description_;
    }

    function decimals() external view returns (uint8) {
        return _decimals;
    }

    function description() external view returns (string memory) {
        return _description;
    }

    function version() external pure returns (uint256) {
        return 1;
    }

    function getRoundData(
        uint80 /* _roundId */
    )
        external
        view
        returns (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        )
    {
        return (_roundId, _price, block.timestamp, block.timestamp, _roundId);
    }

    function latestRoundData()
        external
        view
        returns (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        )
    {
        return (_roundId, _price, block.timestamp, block.timestamp, _roundId);
    }

    /**
     * @notice Update the mock price (for testing)
     * @param newPrice New price to set
     */
    function updatePrice(int256 newPrice) external {
        _price = newPrice;
        _roundId++;
    }
}