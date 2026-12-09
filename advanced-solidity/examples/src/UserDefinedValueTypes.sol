// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title User Defined Value Types
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/user-defined-value-types/), MIT.
 *
 * `type Price is uint128;` creates a NEW type with zero runtime cost.
 * The compiler stops you from mixing it up with plain integers or other types:
 *
 *   Price p = Price.wrap(100);   uint128 raw = Price.unwrap(p);
 *   Price + Quantity             -> compile error (good!)
 *
 * Since 0.8.19 you can attach operators with `using {f as +} for T global;`.
 * Real-world use: Uniswap V4 (Currency, PoolId, BalanceDelta).
 */

type Price is uint128;
type Quantity is uint128;

function addPrice(Price a, Price b) pure returns (Price) {
    return Price.wrap(Price.unwrap(a) + Price.unwrap(b));
}

function eqPrice(Price a, Price b) pure returns (bool) {
    return Price.unwrap(a) == Price.unwrap(b);
}

using {addPrice as +, eqPrice as ==} for Price global;

/// @dev Pack two uint128 values into one uint256 word.
type Packed is uint256;

library PackedLib {
    function pack(uint128 high, uint128 low) internal pure returns (Packed) {
        return Packed.wrap((uint256(high) << 128) | uint256(low));
    }

    function hi(Packed p) internal pure returns (uint128) {
        return uint128(Packed.unwrap(p) >> 128);
    }

    function lo(Packed p) internal pure returns (uint128) {
        return uint128(Packed.unwrap(p));
    }
}

contract Shop {
    using PackedLib for Packed;

    mapping(uint256 => Price) public priceOf;

    function setPrice(uint256 item, Price price) external {
        priceOf[item] = price;
    }

    /// Price * Quantity has to be explicit - the types document the units.
    function cost(uint256 item, Quantity qty) external view returns (uint256) {
        return uint256(Price.unwrap(priceOf[item])) * Quantity.unwrap(qty);
    }

    function bundlePrice(uint256 a, uint256 b) external view returns (Price) {
        return priceOf[a] + priceOf[b]; // uses the attached operator
    }

    function samePrice(uint256 a, uint256 b) external view returns (bool) {
        return priceOf[a] == priceOf[b];
    }

    function packDemo(uint128 x, uint128 y) external pure returns (uint128, uint128) {
        Packed p = PackedLib.pack(x, y);
        return (p.hi(), p.lo());
    }
}
