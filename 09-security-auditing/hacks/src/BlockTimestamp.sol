// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Lesson 12 - Block Timestamp Manipulation
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/hacks/block-timestamp-manipulation/), MIT.
 *
 * WARNING: Roulette is INTENTIONALLY VULNERABLE. Do not deploy it.
 *
 * BACKGROUND
 *   The block producer sets block.timestamp. On Ethereum PoS it is fixed to
 *   12-second slots, but the producer still chooses WHICH block includes a
 *   transaction. On many L2s and sidechains the timestamp itself is flexible.
 *
 * THE BUG
 *   Roulette pays out when block.timestamp % 15 == 0 - a value a block
 *   producer can control or choose.
 *
 * THE FIX
 *   - Never use block.timestamp as a source of randomness.
 *   - It is fine for coarse time (deadlines in hours or days). Rough rule:
 *     if your logic still works when time is off by ~15 seconds, it is safe.
 */
contract Roulette {
    uint256 public pastBlockTime;

    constructor() payable {}

    function spin() external payable {
        require(msg.value == 10 ether, "Must send 10 ether to play");
        require(block.timestamp != pastBlockTime, "One spin per block");

        pastBlockTime = block.timestamp;

        if (block.timestamp % 15 == 0) {
            (bool sent,) = msg.sender.call{value: address(this).balance}("");
            require(sent, "Failed to send Ether");
        }
    }
}
