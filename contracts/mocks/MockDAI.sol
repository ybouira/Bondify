// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title MockDAI
 * @notice Mock DAI token for testing purposes
 * @dev Implements a simple ERC20 with minting capabilities
 */
contract MockDAI is ERC20, Ownable {
    uint8 private _decimals;

    constructor() ERC20("Mock DAI", "mDAI") Ownable(msg.sender) {
        _decimals = 18;
        _mint(msg.sender, 1_000_000 * 10 ** decimals());
    }

    /**
     * @notice Mint tokens to any address (for testing)
     * @param to Recipient address
     * @param amount Amount to mint
     */
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }

    /**
     * @notice Faucet function for testing - anyone can mint
     * @param amount Amount to mint to sender
     */
    function faucet(uint256 amount) external {
        require(amount <= 10_000 * 10 ** decimals(), "MockDAI: Faucet limit exceeded");
        _mint(msg.sender, amount);
    }

    function decimals() public view virtual override returns (uint8) {
        return _decimals;
    }
}