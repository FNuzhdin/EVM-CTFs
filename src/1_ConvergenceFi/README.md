# CTF Level: Convergence Finance Hack

## 🎯 Objective
Your goal is to find a way to bypass the protocol rules and obtain an unlimited amount of **CVG** tokens for yourself.

To pass this level, you must finish the transaction with a balance of **more than 1,000,000 CVG tokens**.

## 🛠 Instructions

1.  **Write the Exploit**:
    *   Open `test/1_ConvergenceFi/CvxRewards.t.sol` (or the corresponding test file in your structure).
    *   Locate the function `testExploitLevel()`.
    *   Write your exploit logic **inside this function**. You may create auxiliary contracts within the test file if needed.

2.  **Verify**:
    *   Run the test using Foundry:
        ```bash
        forge test --match-test testExploitLevel
        ```
    *   If the test passes, you have successfully reproduced the hack!

---

## 📖 Background Story

**Convergence Finance** is a decentralized protocol designed to tokenize real-world assets and optimize yield generation for users within the Curve and Convex ecosystems.

The contracts provided in this challenge represent a **Reward Distribution System**.
The developers intended to create a convenient feature for users who staked tokens across multiple different staking contracts (e.g., for `cvgCVX`, `cvgCRV`, etc.).

Instead of claiming rewards from each contract individually (which costs a lot of gas), the `CvxRewardDistributor` was designed as a central hub. It allows users to claim rewards from **multiple staking positions** in a single transaction via the `claimMultipleStaking` function.

### The Incident
On **August 1, 2024**, the Convergence Finance protocol suffered a critical security breach.

An attacker discovered a vulnerability in the reward distribution logic that allowed them to get unauthorized CVG tokens. The exploit resulted in the theft and subsequent dumping of approximately **$210,000** worth of assets.

**Can you find the oversight that cost the protocol $210k?**

---

## ⚠️ Disclaimer
This challenge is a simulation based on a real-world vulnerability. It is created for **educational purposes only**. The goal is to learn how to identify and prevent smart contract vulnerabilities.