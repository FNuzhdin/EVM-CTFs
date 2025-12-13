### EVM Smart Contract Security CTF

Welcome to the **EVM Foundry CTF** collection! 🚩

This repository contains a series of smart contract security challenges designed to test and improve your Solidity hacking skills. Each level represents a unique vulnerability pattern found in real-world DeFi protocols.

## 📂 Project Structure

The repository is organized to separate the vulnerable logic from your exploit environment:

*   **`src/` (The Puzzle):** Contains the vulnerable smart contracts for each level. Each challenge has its own subfolder (e.g., `src/1_ConvergenceFi/`). Inside, you will often find a `README.md` with specific rules and the backstory for that level.
*   **`test/` (The Solution):** Contains the Foundry test files where you will write your exploits. Each folder in `src` has a corresponding folder in `test`.

**Example:**
```text
├── src/
│   └── 1_ConvergenceFi/          <-- Vulnerable Contracts & Rules
│       ├── CvxRewards.sol
│       └── README.md
│
└── test/
    └── 1_ConvergenceFi/          <-- Write your exploit here
        └── CvxRewards.t.sol
```

## 🚀 Setup & Installation

To solve these challenges, you need **Foundry** and **Node.js** installed on your machine.

### 1. Clone the Repository
```bash
git clone <REPO_URL>
```

### 2. Install Dependencies
This project uses a hybrid approach for dependencies: **OpenZeppelin** and **Forge Std**.

**Install Forge Standard Library**
This command will create the `lib/` directory and download the necessary Foundry components.
```bash
forge install foundry-rs/forge-std --no-commit

forge install OpenZeppelin/openzeppelin-contracts --no-commit
```

*Note: Ensure your `remappings.txt` is configured correctly if you encounter import errors (it is pre-configured in this repo).*

## ⚔️ How to Play

1.  **Choose a Level:** Go to `src/` and pick a challenge folder. Read the specific `README.md` inside to understand the objective and the victory conditions (usually stealing funds).
2.  **Analyze the Code:** Find the vulnerability in the contracts located in `src/`.
3.  **Write the Exploit:** Open the corresponding test file in `test/`. Look for the `testExploitLevel()` function and write your attack logic there.
4.  **Verify the Hack:** Run the specific test to see if you passed the level.

```bash
# Example command to run a specific test
forge test --mt testExploitLevel

# Example command to run a specific contract 
forge test --mc PrimeLendingTest
```

If the test passes, congratulations! You have hacked the contract.

---

## ⚠️ Disclaimer
These challenges are for **educational purposes only**. The code provided contains intentional vulnerabilities. **DO NOT** use this code in production environments.