// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Bitwise Operators and Bitmaps
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/bitwise/), MIT.
 *
 *   &  and      x & y      1 only where both are 1
 *   |  or       x | y      1 where either is 1
 *   ^  xor      x ^ y      1 where they differ
 *   ~  not      ~x         flip every bit
 *   << shl      x << n     x * 2**n
 *   >> shr      x >> n     x / 2**n
 *
 * BITMAP - the practical payoff
 *   Store 256 booleans in ONE storage slot instead of 256 slots. Used for
 *   "has this index already claimed?" in large airdrops (Uniswap's
 *   MerkleDistributor) and for nonces in Permit2.
 */
contract Bitwise {
    function and(uint256 x, uint256 y) external pure returns (uint256) {
        return x & y;
    }

    function or(uint256 x, uint256 y) external pure returns (uint256) {
        return x | y;
    }

    function xor(uint256 x, uint256 y) external pure returns (uint256) {
        return x ^ y;
    }

    function not(uint8 x) external pure returns (uint8) {
        return ~x;
    }

    function shiftLeft(uint256 x, uint256 bits) external pure returns (uint256) {
        return x << bits;
    }

    function shiftRight(uint256 x, uint256 bits) external pure returns (uint256) {
        return x >> bits;
    }

    /// @notice Last n bits of x, e.g. getLastNBits(0b1101, 3) == 0b101
    function getLastNBits(uint256 x, uint256 n) external pure returns (uint256) {
        uint256 mask = (1 << n) - 1;
        return x & mask;
    }

    /// @notice Index of the most significant set bit (binary search)
    function mostSignificantBit(uint256 x) external pure returns (uint8 msb) {
        require(x > 0, "x = 0");
        if (x >= 2 ** 128) { x >>= 128; msb += 128; }
        if (x >= 2 ** 64) { x >>= 64; msb += 64; }
        if (x >= 2 ** 32) { x >>= 32; msb += 32; }
        if (x >= 2 ** 16) { x >>= 16; msb += 16; }
        if (x >= 2 ** 8) { x >>= 8; msb += 8; }
        if (x >= 2 ** 4) { x >>= 4; msb += 4; }
        if (x >= 2 ** 2) { x >>= 2; msb += 2; }
        if (x >= 2) { msb += 1; }
    }
}

/// @dev 256 claim flags per storage word.
contract BitmapClaims {
    mapping(uint256 => uint256) private claimedBitMap;

    function isClaimed(uint256 index) public view returns (bool) {
        uint256 word = claimedBitMap[index / 256];
        uint256 mask = 1 << (index % 256);
        return word & mask != 0;
    }

    function setClaimed(uint256 index) external {
        require(!isClaimed(index), "Already claimed");
        claimedBitMap[index / 256] |= 1 << (index % 256);
    }
}
