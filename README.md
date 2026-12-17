# AETHER PROTOCOL

**Upgradeable DeFi Vault & Risk Management Infrastructure**

[![Solidity](https://img.shields.io/badge/Solidity-0.8.24-blue)]()
[![Foundry](https://img.shields.io/badge/Built%20with-Foundry-orange)]()
[![Tests](https://img.shields.io/badge/Tests-56%20passing-brightgreen)]()
[![Coverage](https://img.shields.io/badge/Coverage-84.5%25-yellow)]()
[![Sepolia](https://img.shields.io/badge/Deployed-Sepolia-purple)]()

---

## 📌 Status

| Module | Status | Sepolia Address |
| :--- | :--- | :--- |
| **ERC-4626 Vault (Proxy)** | ✅ Deployed & Verified | [`0x1bE3b171848b3FFEb21f64A5CBcB5579b23f382e`](https://sepolia.etherscan.io/address/0x1bE3b171848b3FFEb21f64A5CBcB5579b23f382e) |
| **Vault Implementation** | ✅ Deployed & Verified | [`0x24d93d14c3Fb9f54A999d1441e8AE3853AD797c8`](https://sepolia.etherscan.io/address/0x24d93d14c3Fb9f54A999d1441e8AE3853AD797c8) |
| **AetherToken (ERC20Votes)** | ✅ Deployed & Verified | [`0xB6127998eb92e233DBC25C008b788e174BAE8d5F`](https://sepolia.etherscan.io/address/0xB6127998eb92e233DBC25C008b788e174BAE8d5F) |
| **TimelockController** | ✅ Deployed & Verified | [`0x36b4d40384e974d3067050111cfB5F823FCBf1Ed`](https://sepolia.etherscan.io/address/0x36b4d40384e974d3067050111cfB5F823FCBf1Ed) |
| **AetherGovernor** | ✅ Deployed & Verified | [`0x3B17E7f41Ec5B84c028d5E94F2F28dC9968a66EC`](https://sepolia.etherscan.io/address/0x3B17E7f41Ec5B84c028d5E94F2F28dC9968a66EC) |
| **Aave V3 Strategy** | ✅ Compiled | — |
| **Oracle Guard (Chainlink)** | ✅ Compiled | — |
| **Flash Loan Executor** | ✅ Compiled | — |
| **Coverage Validation** | ✅ 84.5% | — |
| **Audit & Final Deployment** | ⬜ Planned | — |

---

## 🏗️ Architecture

```mermaid
graph TD
    A[ERC-4626 Vault Proxy] --> B[UUPS Implementation]
    A --> C[Oracle Guard - Chainlink]
    A --> D[Aave V3 Strategy]
    A --> E[Flash Loan Executor]
    F[Governance: Token + Governor + Timelock] --> A
```

**Deposit flow:** user deposits USDC, the Vault checks the Oracle Guard, shares are minted, then `allocate()` (capped) sends capital to the Strategy, which supplies to Aave V3 and holds aTokens.

**Governance flow:** proposal, 1-week vote, queued in the Timelock, executed after the 2-day delay.

---

## 🧪 Test Results

- 56 automated tests passing (unit, fuzz, and invariant tests)
- 128,000 invariant handler calls without reverts
- 84.5% test coverage (lines)
- Protection against ERC-4626 share inflation via `_decimalsOffset()`

---

## 🛡️ Threat Model

| Threat | Mitigation | Residual Risk |
| :--- | :--- | :--- |
| Share inflation attack | `_decimalsOffset()` in ERC-4626 vault | Low (mitigated) |
| Oracle manipulation | Chainlink Oracle Guard blocks stale/manipulated prices on deposits | Medium (oracle dependency remains) |
| Aave protocol risk | Allocation cap limits exposure; emergency withdraw function | Medium (inherent DeFi risk) |
| Centralization (EOA owner) | Governance (Governor + Timelock) controls upgrades; owner is currently EOA | High (until ownership is transferred to Timelock) |
| Flash loan abuse | Flash Loan Executor is a Proof of Concept; not audited | High (experimental) |

---

## 📊 Gas Report

## 📊 Gas Report

Summary of gas costs from `forge test --gas-report` (56 tests passing):

| Contract / Function | Avg Gas |
| :--- | :--- |
| **AetherVault** | |
| deposit | 47,264 |
| redeem | 36,325 |
| mint | 50,315 |
| withdraw | 56,061 |
| allocate | 69,893 |
| deallocate | 60,947 |
| emergencyWithdraw | 66,895 |
| totalAssets | 10,067 |
| **AetherAaveStrategy** | |
| supply | 62,870 |
| withdraw | 60,657 |
| **AetherOracleGuard** | |
| getValidatedPrice | 7,801 |
| **AetherGovernor** | |
| propose | 67,868 |
| castVote | 82,742 |
| queue | 143,434 |
| execute | 92,715 |
| **AetherToken** | |
| delegate | 94,612 |
| transfer | 59,501 |
| permit | 49,308 |

*Note: Gas costs are measured on the local Foundry test environment and may vary slightly on-chain.*

!-- Paste the summarized output of `forge test --gas-report` here: deposit, withdraw, allocate, propose. -->

---

## 🧠 Design Decisions & Limitations

- **ERC-4626 + Aave:** The Vault adheres to the ERC-4626 standard, allowing composability with other DeFi protocols. Aave V3 integration enables yield generation on idle capital while maintaining liquidity.
- **Oracle Guard:** We validate USDC price only on deposits, not withdrawals. This protects against manipulation during capital entry without blocking users from exiting during a crisis.
- **UUPS + Timelock:** Upgrades are authorized via UUPS and require governance approval through the Timelock (2-day delay), ensuring no single party can unilaterally upgrade the Vault.
- **Known Limitations:** The Vault owner is currently an EOA (next step: transfer to Timelock). The Flash Loan Executor is an experimental proof of concept, not intended for production use. The contracts have not been formally audited by a third party.

---

## 🛠️ Tech Stack

Solidity 0.8.24 · Foundry · OpenZeppelin · ERC-4626 · UUPS · Aave V3 · Chainlink

---

## 🚀 Quick Start

```bash
git clone https://github.com/higorfernandohf0-lgtm/AETHER-PROTOCOL.git
cd AETHER-PROTOCOL
forge install
forge build
forge test
```

---

## 📄 License

MIT
