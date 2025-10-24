// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../contracts/BondifyVault.sol";
import "../contracts/mocks/MockDAI.sol";
import "../contracts/mocks/MockChainlinkAggregator.sol";

contract DeployBondify is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        vm.startBroadcast(deployerPrivateKey);

        // Deploy Mock DAI
        MockDAI dai = new MockDAI();
        console.log("MockDAI deployed at:", address(dai));

        // Deploy Vault
        BondifyVault vault = new BondifyVault(
            IERC20(address(dai)),
            "Bondify Vault DAI",
            "bvDAI",
            500,  // 5% APR
            30 days,  // 30-day epochs
            200   // 2% penalty
        );
        console.log("BondifyVault deployed at:", address(vault));

        // Deploy Mock Chainlink Price Feed
        MockChainlinkAggregator priceFeed = new MockChainlinkAggregator(
            100e8,
            8,
            "ETH/USD"
        );
        console.log("MockChainlinkAggregator deployed at:", address(priceFeed));

        vm.stopBroadcast();
    }
}