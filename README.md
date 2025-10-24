# 💰 Bondify – DeFi Fixed-Income Protocol

[![Solidity](https://img.shields.io/badge/Solidity-0.8.20-e6e6e6?logo=solidity&logoColor=black)](https://soliditylang.org/)
[![Foundry](https://img.shields.io/badge/Built%20with-Foundry-FFDB1C.svg)](https://getfoundry.sh/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Tests](https://img.shields.io/badge/Tests-55%20Passing-success)]()
[![Coverage](https://img.shields.io/badge/Coverage-95.74%25-brightgreen)]()

A production-grade ERC-4626 compliant yield vault that tokenizes fixed-term bonds with configurable interest rates and early withdrawal penalties.

## 🎯 Overview

Bondify enables users to deposit base tokens (e.g., DAI) and receive bond tokens that accrue interest at a fixed APR over configurable epochs. The protocol implements sophisticated interest accrual mechanics with support for early withdrawals (with penalties) and optional variable interest rates via Chainlink price feeds.

## 🏗️ Architecture

```txt
┌─────────────┐
│   User      │
└──────┬──────┘
       │ deposit(DAI)
       ▼
┌─────────────────────────────────┐
│     BondifyVault (ERC-4626)     │
│  ┌───────────────────────────┐  │
│  │  Interest Accrual Engine  │  │
│  │  - Fixed APR: 5%          │  │
│  │  - Epoch-based            │  │
│  │  - Compound interest      │  │
│  └───────────────────────────┘  │
│  ┌───────────────────────────┐  │
│  │  Bond Management          │  │
│  │  - Maturity tracking      │  │
│  │  - Penalty calculation    │  │
│  │  - Yield distribution     │  │
│  └───────────────────────────┘  │
└─────────────────────────────────┘
       │ receive bvDAI tokens
       ▼
┌──────────────┐
│  Bond Tokens │
│  (ERC-4626)  │
└──────────────┘
```

## 📊 Flow Diagrams

### Deposit Flow

```txt
User → approve(DAI) → deposit(amount) → mint(shares) → BondDeposit created
                                                      → maturityEpoch set
                                                      → start accruing interest
```

### Interest Accrual Flow

```txt
Epoch Timer → advanceEpoch() → _accrueInterest() → calculate interest
                                                  → update accInterestPerShare
                                                  → distribute to all depositors
```

### Withdrawal Flow

```txt
User → redeem(shares) → check maturity → calculate penalty (if early)
                                       → _updateUserYield()
                                       → burn shares
                                       → transfer assets (minus penalty)
```

### Yield Claiming Flow

```txt
User → claimYield() → _updateUserYield() → transfer claimable yield
                                         → reset claimableYield[user]
```

## ✨ Features

### Core Functionality

- **ERC-4626 Compliant**: Full compatibility with the tokenized vault standard
- **Fixed APR**: Configurable annual percentage rate (default: 5%)
- **Epoch-Based Accrual**: Interest accrues over configurable time periods (default: 30 days)
- **Early Withdrawal Penalties**: Configurable penalty for withdrawals before maturity (default: 2%)
- **Yield Claiming**: Separate function to claim accumulated interest
- **Multi-User Support**: Accurate yield distribution across multiple depositors

### Advanced Features

- **Variable Interest Rates**: Optional Chainlink price feed integration
- **Pausable**: Emergency pause functionality
- **Gas Optimized**: Efficient storage patterns and calculation methods
- **Reentrancy Protected**: NonReentrant guards on all state-changing functions
- **Comprehensive Events**: Detailed event emissions for off-chain tracking

## 🚀 Quick Start

### Prerequisites

```bash
# Install Foundry
curl -L https://foundry.paradigm.xyz | bash
foundryup

# Install dependencies
forge install OpenZeppelin/openzeppelin-contracts
forge install smartcontractkit/chainlink-brownie-contracts
forge install foundry-rs/forge-std
```

### Installation

```bash
git clone https://github.com/ybouira/bondify.git
cd bondify
forge install
forge build
```

### Testing

```bash
# Run all tests
forge test

# Run with gas report
forge test --gas-report

# Run with coverage
forge coverage

# Run specific test
forge test --match-test test_Deposit -vvv

# Run fuzz tests
forge test --match-contract Fuzz
```

### Deployment

#### Local Deployment

```bash
# Start local node
anvil

# Deploy (in another terminal)
forge script script/Deploy.s.sol:DeployBondify --rpc-url http://localhost:8545 --broadcast
```

#### Testnet Deployment

```bash
# Set environment variables
export PRIVATE_KEY=your_private_key
export SEPOLIA_RPC_URL=your_rpc_url
export ETHERSCAN_API_KEY=your_api_key

# Deploy to Sepolia
forge script script/Deploy.s.sol:DeployBondify --rpc-url $SEPOLIA_RPC_URL --broadcast --verify
```

## 📖 Usage Examples

### Depositing Assets

```solidity
// Approve vault
dai.approve(address(vault), amount);

// Deposit and receive bond tokens
uint256 shares = vault.deposit(amount, msg.sender);

// Check bond info
BondifyVault.BondDeposit memory bond = vault.getUserBond(msg.sender);
console.log("Maturity Epoch:", bond.maturityEpoch);
```

### Withdrawing Assets

```solidity
// After maturity (no penalty)
vault.redeem(shares, msg.sender, msg.sender);

// Early withdrawal (with penalty)
uint256 penalty = vault.calculatePenalty(msg.sender, amount);
vault.redeem(shares, msg.sender, msg.sender);
```

### Claiming Yield

```solidity
// Check pending yield
uint256 pending = vault.pendingYield(msg.sender);

// Claim accumulated yield
uint256 claimed = vault.claimYield();
```

## 🔧 Configuration

### Constructor Parameters

```solidity
constructor(
    IERC20 asset_,              // Underlying asset (e.g., DAI)
    string memory name_,         // Vault token name
    string memory symbol_,       // Vault token symbol
    uint256 apr_,               // Annual percentage rate (basis points)
    uint256 epochDuration_,     // Epoch duration (seconds)
    uint256 penalty_            // Early withdrawal penalty (basis points)
)
```

### Admin Functions

```solidity
// Update APR
vault.setAPR(1000); // 10%

// Update epoch duration
vault.setEpochDuration(7 days);

// Update penalty
vault.setEarlyWithdrawalPenalty(500); // 5%

// Enable variable rates
vault.setPriceFeed(priceFeedAddress, true);

// Pause/unpause
vault.pause();
vault.unpause();
```

## 📊 Gas Report

| Function          | Avg Gas | Median Gas |
|-------------------|---------|------------|
| deposit           | 184,307 | 193,051    |
| redeem            | 84,685  | 82,129     |
| claimYield        | 65,033  | 79,959     |
| advanceEpoch      | 103,330 | 103,913    |
| withdraw          | 82,079  | 82,079     |

## ✅ Test Coverage

```powershell
55/55 tests passing | 1000+ fuzz runs
```

| File                  | % Lines  | % Statements | % Branches | % Funcs |
|-----------------------|----------|--------------|------------|----------|
| BondifyVault.sol      | 95.74%   | 89.47%       | 54.55%     | 100.00% |
| MockDAI.sol           | 100.00%  | 100.00%      | 100.00%    | 100.00% |
| MockChainlink...sol   | 55.56%   | 63.64%       | 100.00%    | 42.86%  |
| **Total**             | **88.50%** | **83.68%** | **56.52%** | **87.18%** |

## 🔐 Security Considerations

- ✅ Reentrancy protection on all external functions
- ✅ Integer overflow protection (Solidity 0.8.20)
- ✅ Access control on admin functions
- ✅ Pausable for emergency situations
- ✅ Comprehensive input validation
- ✅ Fuzz tested with 1000+ iterations

## 📝 Smart Contract Addresses

### Testnet (Sepolia)

- **BondifyVault:** [`0x19376e868E2640B2C76D2054c9121Ea0AB641A8f`](https://sepolia.etherscan.io/address/0x19376e868e2640b2c76d2054c9121ea0ab641a8f)
- **MockDAI:** [`0x1162f0FA3C06EF40822F6AFAF2985052E384993B`](https://sepolia.etherscan.io/address/0x1162f0fa3c06ef40822f6afaf2985052e384993b)
- **MockChainlinkAggregator:** [`0xfD7c3312f4FA1785E57AF52a304bc870dC427b3c`](https://sepolia.etherscan.io/address/0xfd7c3312f4fa1785e57af52a304bc870dc427b3c)

> **Note:** This is a portfolio/educational project. Not audited for mainnet deployment.

## 🧪 Testing Checklist

- ✅ ERC-4626 compliant
- ✅ Interest math accurate under fuzzing
- ✅ 100% test coverage on deposit/withdraw logic
- ✅ Gas report included
- ✅ Early withdrawal penalties work correctly
- ✅ Multi-user yield distribution accurate
- ✅ Epoch advancement works correctly
- ✅ Variable interest rates functional

## 📚 Additional Resources

- [ERC-4626 Specification](https://eips.ethereum.org/EIPS/eip-4626)
- [OpenZeppelin ERC4626 Docs](https://docs.openzeppelin.com/contracts/4.x/erc4626)
- [Foundry Book](https://book.getfoundry.sh/)

## 📄 License

MIT License - see LICENSE file for details

## 🤝 Contributing

Contributions welcome! Please open an issue or submit a PR.

## 👤 Author

Built by [Youssef Bouira](https://github.com/ybouira)

## ⭐ Show Your Support

Give a ⭐️ if this project helped you learn about DeFi development!

## 🎓 Project Status

**Educational/Portfolio Project** - Demonstrates:

- Advanced Solidity patterns (ERC-4626, snapshot accounting)
- Comprehensive testing methodology (95%+ coverage)
- Production-grade security practices
- DeFi protocol development

⚠️ **Not audited** - Use at your own risk. Testnet deployment only.