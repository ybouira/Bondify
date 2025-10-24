// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../contracts/BondifyVault.sol";
import "../contracts/mocks/MockDAI.sol";

/**
 * @title BondifyVaultFuzzTest
 * @notice Fuzzing tests for BondifyVault to ensure robustness
 */
contract BondifyVaultFuzzTest is Test {
    BondifyVault public vault;
    MockDAI public dai;

    address public alice;
    address public bob;

    uint256 constant APR = 500;
    uint256 constant EPOCH_DURATION = 30 days;
    uint256 constant PENALTY = 200;

    function setUp() public {
        alice = makeAddr("alice");
        bob = makeAddr("bob");

        dai = new MockDAI();
        vault = new BondifyVault(
            IERC20(address(dai)),
            "Bondify Vault Token",
            "bvDAI",
            APR,
            EPOCH_DURATION,
            PENALTY
        );

        // Fund accounts with large amounts
        dai.mint(alice, type(uint128).max);
        dai.mint(bob, type(uint128).max);

        vm.prank(alice);
        dai.approve(address(vault), type(uint256).max);
        vm.prank(bob);
        dai.approve(address(vault), type(uint256).max);
    }

    /*//////////////////////////////////////////////////////////////
                        DEPOSIT FUZZING
    //////////////////////////////////////////////////////////////*/

    function testFuzz_Deposit(uint256 amount) public {
        amount = bound(amount, 1e18, type(uint96).max);

        vm.prank(alice);
        uint256 shares = vault.deposit(amount, alice);

        assertEq(vault.balanceOf(alice), shares);
        assertEq(vault.totalAssets(), amount);
        assertGt(shares, 0);
    }

    function testFuzz_MultipleDeposits(uint256 amount1, uint256 amount2) public {
        amount1 = bound(amount1, 1e18, type(uint96).max);
        amount2 = bound(amount2, 1e18, type(uint96).max);

        vm.prank(alice);
        uint256 shares1 = vault.deposit(amount1, alice);

        vm.prank(bob);
        uint256 shares2 = vault.deposit(amount2, bob);

        assertEq(vault.totalAssets(), amount1 + amount2);
        assertEq(vault.balanceOf(alice), shares1);
        assertEq(vault.balanceOf(bob), shares2);
    }

    function testFuzz_DepositAndWithdraw(uint256 amount) public {
        amount = bound(amount, 1e18, type(uint96).max);

        vm.prank(alice);
        uint256 shares = vault.deposit(amount, alice);

        // Advance to maturity
        vm.warp(block.timestamp + EPOCH_DURATION + 1);
        vault.advanceEpoch();

        vm.prank(alice);
        uint256 assets = vault.redeem(shares, alice, alice);

        assertGe(assets, amount); // Should get at least deposit back (plus interest)
        assertEq(vault.balanceOf(alice), 0);
    }

    /*//////////////////////////////////////////////////////////////
                        WITHDRAWAL FUZZING
    //////////////////////////////////////////////////////////////*/

    function testFuzz_EarlyWithdrawal(uint256 amount) public {
        amount = bound(amount, 1e18, type(uint96).max);

        vm.prank(alice);
        uint256 shares = vault.deposit(amount, alice);

        vm.prank(alice);
        uint256 assets = vault.redeem(shares, alice, alice);

        uint256 expectedPenalty = (amount * PENALTY) / 10_000;
        uint256 expectedAssets = amount - expectedPenalty;

        assertEq(assets, expectedAssets);
    }

    function testFuzz_PartialWithdrawal(uint256 depositAmount, uint256 withdrawPercent) public {
        depositAmount = bound(depositAmount, 1e18, type(uint96).max);
        withdrawPercent = bound(withdrawPercent, 1, 100);

        vm.prank(alice);
        uint256 shares = vault.deposit(depositAmount, alice);

        uint256 withdrawShares = (shares * withdrawPercent) / 100;

        vm.prank(alice);
        vault.redeem(withdrawShares, alice, alice);

        assertEq(vault.balanceOf(alice), shares - withdrawShares);
    }

    /*//////////////////////////////////////////////////////////////
                        INTEREST FUZZING
    //////////////////////////////////////////////////////////////*/

    function testFuzz_InterestAccrual(uint256 amount, uint256 epochs) public {
        amount = bound(amount, 1e18, 1e24); // Cap to avoid mint overflow with interest
        epochs = bound(epochs, 1, 12);
        
        // Skip if total interest would be too large
        uint256 maxInterest = (amount * APR * EPOCH_DURATION * epochs) / (10_000 * 365 days);
        vm.assume(amount + maxInterest < type(uint128).max);
        
        vm.prank(alice);
        vault.deposit(amount, alice);
        uint256 initialAssets = vault.totalAssets();
        for (uint256 i = 0; i < epochs; i++) {
            vm.warp(block.timestamp + EPOCH_DURATION + 1);
            vault.advanceEpoch();
        }
        assertGt(vault.totalAssets(), initialAssets);
    }
}