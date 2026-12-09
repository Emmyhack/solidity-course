// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Gas Golf
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/gas-golf/), MIT.
 *
 * Task: sum every element that is even AND below 99.
 * Each step below is one technique. Run the test with `forge test --mc GasGolf -vv`
 * to see the gas used by each version.
 *
 *   1. calldata instead of memory for read-only array arguments
 *   2. load the state variable into a local (memory/stack) variable once
 *   3. short-circuit: combine conditions so the cheap one is checked first
 *   4. unchecked { ++i } - the loop counter cannot overflow
 *   5. cache array length
 *   6. cache nums[i] in a local variable
 */
contract GasGolf {
    uint256 public total;

    // Start: [1, 2, 3, 4, 5, 100]
    function sumIfEvenAndLessThan99_Naive(uint256[] memory nums) external {
        for (uint256 i = 0; i < nums.length; i += 1) {
            bool isEven = nums[i] % 2 == 0;
            bool isLessThan99 = nums[i] < 99;
            if (isEven && isLessThan99) {
                total += nums[i]; // SSTORE in every iteration
            }
        }
    }

    function sumIfEvenAndLessThan99_Optimized(uint256[] calldata nums) external {
        uint256 _total = total; // one SLOAD
        uint256 len = nums.length; // cached length

        for (uint256 i = 0; i < len;) {
            uint256 num = nums[i]; // cached element
            if (num % 2 == 0 && num < 99) {
                _total += num;
            }
            unchecked {
                ++i; // i < len, cannot overflow
            }
        }

        total = _total; // one SSTORE
    }
}
