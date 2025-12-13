// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {MockToken, SimpleFlashLoan, PrimeLending} from "@src/2_DeltaPrime/PrimeLending.sol";
import {DeltaPrimeExploit} from "@exploits/2_DeltaPrime_Exploit.sol";

contract PrimeLendingTest is Test {
    MockToken public usdc;
    MockToken public wbtc;
    SimpleFlashLoan public flashLoanPool;
    PrimeLending public lendingPool;

    constructor() {
        usdc = new MockToken("USD Coin", "USDC");
        wbtc = new MockToken("Wrapped BTC", "WBTC");

        flashLoanPool = new SimpleFlashLoan(address(usdc));
        lendingPool = new PrimeLending(address(usdc), address(wbtc));

        usdc.mint(address(flashLoanPool), 10_000_000 * 10 ** 18);

        wbtc.mint(address(lendingPool), 100 * 10 ** 18);
    }

    function testExploitLevel() public {
        /* YOUR EXPLOIT GOES HERE */

        DeltaPrimeExploit exploit = new DeltaPrimeExploit(
            address(usdc),
            address(wbtc),
            address(flashLoanPool),
            address(lendingPool)
        );

        exploit.attack();

        assertTrue(this.isSolved(), "Exploit failed: Not enough WBTC");
    }

    // GOAL: Get the required amount of tokens to your address.
    function isSolved() external view returns (bool) {
        return wbtc.balanceOf(msg.sender) >= 50 * 10 ** 18;
    }
}
