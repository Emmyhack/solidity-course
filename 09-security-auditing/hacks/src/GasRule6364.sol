// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Lesson 17 - The 63/64 Gas Rule
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/hacks/63-64-gas-rule/), MIT.
 *
 * WARNING: GasRefunder is INTENTIONALLY VULNERABLE. Do not deploy it.
 *
 * BACKGROUND (EIP-150)
 *   An external call can receive at most 63/64 of the gas left. The caller
 *   always keeps 1/64.
 *
 *         g*            63/64 g*
 *   A ---------> call ---------> B
 *   g0 = gasleft() measured in A
 *   g1 = gasleft() measured in B
 *
 *   Real gas used between the two measurements:
 *       g0 - g1 - (1/64) g*
 *
 * THE BUG
 *   GasRefunder refunds `g0 - g1`, which overpays by g* / 64. The caller
 *   chooses g* (the tx gas limit), so a huge gas limit gives a huge refund.
 *
 * THE FIX
 *   Since g1 <= 63/64 g*, it follows that g* / 64 >= g1 / 63. Refund at most:
 *       g0 - g1 - g1 / 63
 *   (see `gFixed` below)
 *
 * The same rule also causes "insufficient gas griefing": a relayer can give
 * a sub-call just too little gas, so it fails while the outer call succeeds.
 * Check `gasleft()` after the call, or require a minimum gas amount.
 */
contract GasRelayer {
    function f(address b) external {
        uint256 gasStart = gasleft();
        GasRefunder(payable(b)).g(msg.sender, gasStart);
    }

    function fFixed(address b) external {
        uint256 gasStart = gasleft();
        GasRefunder(payable(b)).gFixed(msg.sender, gasStart);
    }
}

contract GasRefunder {
    event Log(uint256 gas);

    mapping(address => bool) public authorized;

    constructor() {
        authorized[msg.sender] = true;
    }

    receive() external payable {}

    function setAuth(address addr, bool auth) external {
        require(authorized[msg.sender], "not authorized");
        authorized[addr] = auth;
    }

    /// @dev Refunds 1 wei per gas unit "used" (exaggerated so the bug is easy to see).
    function g(address receiver, uint256 gasStart) external {
        require(authorized[msg.sender], "not authorized");

        uint256 gasNow = gasleft();
        uint256 gasUsed = gasStart - gasNow; // BUG: over-counts by g* / 64

        (bool ok,) = receiver.call{value: gasUsed}("");
        require(ok, "send failed");
        emit Log(gasUsed);
    }

    function gFixed(address receiver, uint256 gasStart) external {
        require(authorized[msg.sender], "not authorized");

        uint256 gasNow = gasleft();
        uint256 gasUsed = gasStart - gasNow - (gasNow / 63);

        (bool ok,) = receiver.call{value: gasUsed}("");
        require(ok, "send failed");
        emit Log(gasUsed);
    }
}
