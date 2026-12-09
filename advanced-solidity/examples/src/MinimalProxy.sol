// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Minimal Proxy (EIP-1167 clones)
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/app/minimal-proxy/), MIT.
 *
 * PROBLEM
 *   Deploying the same contract 1,000 times (one vault per user, one wallet
 *   per account ...) means paying for the full bytecode 1,000 times.
 *
 * SOLUTION
 *   Deploy the logic ONCE. Every "copy" is a 45-byte contract that
 *   delegatecalls everything to it:
 *
 *   363d3d373d3d3d363d73 <20-byte implementation> 5af43d82803e903d91602b57fd5bf3
 *   |-- copy calldata --|                          |-- delegatecall, return/revert --|
 *
 *   The 10-byte prefix 3d602d80600a3d3981f3 is the "init code" that returns
 *   the 45-byte runtime code above when deployed.
 *
 * IMPORTANT
 *   Clones have no constructor. Use an `initialize()` function that can run
 *   only once, or anyone can initialize your clone. Production code:
 *   OpenZeppelin `Clones` library (supports CREATE2 clones too).
 */
contract CloneFactory {
    event CloneCreated(address clone, address implementation);

    function clone(address implementation) external returns (address instance) {
        assembly {
            let ptr := mload(0x40)
            // init code (10 bytes) + first part of runtime code (10 bytes)
            mstore(ptr, 0x3d602d80600a3d3981f3363d3d373d3d3d363d73000000000000000000000000)
            // implementation address (20 bytes) at offset 20
            mstore(add(ptr, 0x14), shl(0x60, implementation))
            // rest of runtime code (15 bytes) at offset 40
            mstore(add(ptr, 0x28), 0x5af43d82803e903d91602b57fd5bf30000000000000000000000000000000000)
            // total = 10 + 10 + 20 + 15 = 55 bytes (0x37)
            instance := create(0, ptr, 0x37)
        }
        require(instance != address(0), "clone failed");
        emit CloneCreated(instance, implementation);
    }
}

/// @dev Example implementation used behind clones.
contract CounterImplementation {
    address public owner;
    uint256 public count;
    bool private initialized;

    function initialize(address _owner) external {
        require(!initialized, "already initialized");
        initialized = true;
        owner = _owner;
    }

    function inc() external {
        require(msg.sender == owner, "not owner");
        count++;
    }
}
