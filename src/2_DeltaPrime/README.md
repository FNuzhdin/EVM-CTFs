# CTF Level: DeltaPrime Hack

## 🎯 Objective
Your goal is to drain the liquidity from the `PrimeLending` pool.

To pass this level, you must finish the transaction with a balance of at least **50 WBTC** in your contract (starting from 0).

## 🛠 Instructions

1.  **Analyze the Code**:
    *   Study `src/2_DeltaPrime/PrimeLending.sol`. Focus on how debt is managed and repaid.

2.  **Write the Exploit**:
    *   Open `test/2_DeltaPrime/PrimeLending.t.sol`.
    *   Locate the function `testExploitLevel()`.
    *   Write your exploit logic **inside this function**. You will likely need to deploy a custom attacker contract to handle flash loans and interactions.

3.  **Verify**:
    *   Run the test using Foundry:
        ```bash
        forge test --mc PrimeLendingTest
        ```
    *   If the test passes, you have successfully reproduced the hack!

---

## 📖 Background Story

**DeltaPrime** is a decentralized undercollateralized lending protocol on Avalanche and Arbitrum. It allows users to deposit collateral and borrow funds to invest in other DeFi protocols, all within a unified "Prime Account."

One of the protocol's convenient features is **Debt Swapping** (`swapDebt`). This allows users to easily swap their borrowed assets (e.g., changing a USDC loan to a WBTC loan) or repay debt using liquid assets directly via external aggregators (like ParaSwap or 1inch) without manually unwinding their positions.

### The Incident
On **November 11, 2024**, DeltaPrime suffered a major security exploit.

Attackers manipulated the debt repayment logic. By exploiting a lack of validation in how the protocol handled external swap results, they were able to "repay" loans without actually spending the required tokens. This allowed them to withdraw their collateral while leaving the protocol with bad debt.

The attack was amplified using Flash Loans, resulting in a total loss of approximately **$4.8 million** across the Avalanche and Arbitrum networks.

**Can you find the flaw in the debt verification logic and replicate the heist?**

---

## ⚠️ Disclaimer
This challenge is a simulation based on a real-world vulnerability. It is created for **educational purposes only**. The goal is to learn how to identify and prevent smart contract vulnerabilities.