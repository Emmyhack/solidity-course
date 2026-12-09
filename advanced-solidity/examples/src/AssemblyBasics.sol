// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Inline Assembly (Yul) Basics
 * @notice Adapted from Solidity by Example - assembly-variable, assembly-if,
 *         assembly-loop, assembly-error, assembly-math (https://solidity-by-example.org/), MIT.
 *
 * Yul gives direct access to EVM opcodes. The compiler does NOT protect you:
 *   - no overflow checks (add/mul wrap around)
 *   - no type checks (everything is a 256-bit word)
 *   - you manage memory yourself (the free memory pointer is at 0x40)
 * Use it only where you can measure a real gain, and test it heavily.
 */
contract AssemblyBasics {
    error InsufficientBalance(uint256 available, uint256 required);
    error Overflow();

    // ---------------------------------------------------- variables
    function yulVariable() external pure returns (uint256 z) {
        assembly {
            let x := 123 // local Yul variable
            z := add(x, 456) // assign to the Solidity return variable
        }
    }

    // ---------------------------------------------------- if / switch
    /// @dev Yul `if` has no else. Use `switch` for if/else.
    function min(uint256 x, uint256 y) external pure returns (uint256 z) {
        assembly {
            switch lt(x, y)
            case 1 { z := x }
            default { z := y }
        }
    }

    function isZero(uint256 x) external pure returns (bool z) {
        assembly {
            if iszero(x) { z := 1 }
        }
    }

    // ---------------------------------------------------- loops
    /// @dev Sum of 0 .. n-1
    function sumTo(uint256 n) external pure returns (uint256 total) {
        assembly {
            for { let i := 0 } lt(i, n) { i := add(i, 1) } {
                total := add(total, i)
            }
        }
    }

    // ---------------------------------------------------- math with manual checks
    function safeAdd(uint256 x, uint256 y) external pure returns (uint256 z) {
        assembly {
            z := add(x, y)
            // if it wrapped, the result is smaller than x
            if lt(z, x) {
                mstore(0, 0x35278d12) // Overflow() selector, right-aligned
                revert(0x1c, 0x04) // revert with the 4 selector bytes
            }
        }
    }

    function safeMul(uint256 x, uint256 y) external pure returns (uint256 z) {
        assembly {
            switch x
            case 0 { z := 0 }
            default {
                z := mul(x, y)
                if iszero(eq(div(z, x), y)) { revert(0, 0) }
            }
        }
    }

    // ---------------------------------------------------- custom error with arguments
    function checkBalance(uint256 available, uint256 required) external pure {
        assembly {
            if lt(available, required) {
                let ptr := mload(0x40)
                // selector of InsufficientBalance(uint256,uint256) left-aligned
                mstore(ptr, shl(224, 0xcf479181))
                mstore(add(ptr, 0x04), available)
                mstore(add(ptr, 0x24), required)
                revert(ptr, 0x44)
            }
        }
    }

    // ---------------------------------------------------- reading code / context
    function codeSizeOf(address account) external view returns (uint256 size) {
        assembly {
            size := extcodesize(account)
        }
    }
}
