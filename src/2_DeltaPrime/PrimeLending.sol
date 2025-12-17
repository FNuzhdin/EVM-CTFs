// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

//--------------------------------------------------------------------------------
// Mock token contract
contract MockToken is ERC20, Ownable {
    constructor(
        string memory name,
        string memory symbol
    ) ERC20(name, symbol) Ownable(msg.sender) {}

    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }
}

//--------------------------------------------------------------------------------
// Flash-loan contract for you
interface IFlashLoanReceiver {
    function executeOperation(address token, uint256 amount) external;
}

contract SimpleFlashLoan {
    IERC20 public token;

    constructor(address _token) {
        token = IERC20(_token);
    }

    function flashLoan(uint256 amount) external {
        uint256 balanceBefore = token.balanceOf(address(this));
        require(balanceBefore >= amount, "Not enough liquidity");

        token.transfer(msg.sender, amount);

        IFlashLoanReceiver(msg.sender).executeOperation(address(token), amount);

        uint256 balanceAfter = token.balanceOf(address(this));
        require(balanceAfter >= balanceBefore, "Flash loan not repaid");
    }
}

//--------------------------------------------------------------------------------
// PrimeLending contract
contract PrimeLending {
    IERC20 public usdc; // Collateral token
    IERC20 public wbtc; // Borrow token

    mapping(address => uint256) public deposits; // USDC deposited
    mapping(address => uint256) public debts; // WBTC borrowed

    // 1 WBTC = 90,000 USDC
    uint256 public constant WBTC_PRICE = 90_000;

    // LTV (Loan to Value) = 80%
    uint256 public constant LTV_PERCENT = 80;

    constructor(address _usdc, address _wbtc) {
        usdc = IERC20(_usdc);
        wbtc = IERC20(_wbtc);
    }

    // --- Basic Lending Logic ---
    function deposit(uint256 amount) external {
        require(
            usdc.transferFrom(msg.sender, address(this), amount),
            "Transfer failed"
        );
        deposits[msg.sender] += amount;
    }

    function withdraw(uint256 amount) external {
        require(deposits[msg.sender] >= amount, "Not enough deposit");

        deposits[msg.sender] -= amount;

        require(_checkHealth(msg.sender), "Health factor too low");

        require(usdc.transfer(msg.sender, amount), "Transfer failed");
    }

    function borrow(uint256 amount) external {
        debts[msg.sender] += amount;

        require(_checkHealth(msg.sender), "Health factor too low");

        require(wbtc.transfer(msg.sender, amount), "Not enough liquidity");
    }

    function repay(uint256 amount) external {
        require(debts[msg.sender] >= amount, "Amount exceeds debt");
        require(
            wbtc.transferFrom(msg.sender, address(this), amount),
            "Transfer failed"
        );
        debts[msg.sender] -= amount;
    }

    /**
     * @notice Allows users to swap their debt token (WBTC) to another token to repay debt.
     * @dev In a real scenario, this would call ParaSwap or 1inch.
     * @param amountToRepay The amount of debt (WBTC) the user wants to wipe out.
     * @param swapRouter The address of the swap router (controlled by user).
     * @param swapData The calldata for the swap router.
     */
    function swapDebt(
        uint256 amountToRepay,
        address swapRouter,
        bytes calldata swapData
    ) external {
        require(debts[msg.sender] >= amountToRepay, "Not enough debt");

        debts[msg.sender] -= amountToRepay;

        (bool success, ) = swapRouter.call(swapData);
        require(success, "Swap failed");
    }

    function _checkHealth(address user) internal view returns (bool) {
        uint256 collateralValue = deposits[user]; // USDC value (1 USDC = 1 USD)
        uint256 debtValue = debts[user] * WBTC_PRICE; // WBTC value in USD

        uint256 maxBorrowValue = (collateralValue * LTV_PERCENT) / 100;

        return maxBorrowValue >= debtValue;
    }
}
