# Level 3: Level Finance Hack

## 🎯 Objective
The `LevelReferralController` contract handles reward distribution for top traders using a tiered system.
Your goal is to manipulate the mechanism to claim significantly more tokens than you are entitled to.

*   **Your Legit Reward**: 250 LVL (Epoch 25).
*   **Winning Condition**: Finish with a balance of **> 5,000 LVL**.

## 🛠 Instructions

1.  **Analyze the Code**:
    *   Study `src/3_LevelFi/ReferralController.sol`. 

2.  **Write the Exploit**:
    *   Open `test/3_LevelFi/ReferralController.t.sol`.
    *   Locate the `testExploitLevel()` function.
    *   Write a script that allows you to bypass the claim limits.
    *   *Note:* You act as a legitimate user who has earned rewards for Epoch 25.

3.  **Verify**:
    *   Run the test:
        ```bash
        forge test --mc ReferralControllerTest
        ```

---

## 📖 Background Story

**Level Finance** is a decentralized perpetual exchange on the BNB Chain that offers advanced risk management and loyalty programs for traders.

The protocol features a **Referral System** where users can earn programmatic rewards based on their trading volume and loyalty tier. To improve user experience and save gas costs, the developers implemented a "batch claiming" feature, allowing users to claim rewards from multiple epochs in a single transaction.

### The Incident
The Level Finance referral controller was exploited.

An attacker identified a logical inconsistency in how the smart contract handled batch requests. By constructing a specific input payload, they were able to trick the contract into crediting the same reward multiple times within a single transaction, bypassing the "already claimed" checks.

The exploit resulted in the theft of approximately **214,000 LVL tokens**, which were swapped for roughly **$1,000,000** USD.

**Can you spot the flaw that bypassed the safety checks?**

---

## ⚠️ Disclaimer
This challenge is a simulation based on a real-world vulnerability. It is created for **educational purposes only**. The goal is to learn how to identify and prevent smart contract vulnerabilities.