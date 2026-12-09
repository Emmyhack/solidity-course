// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Lesson 04 - Accessing Private Data
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/hacks/accessing-private-data/), MIT.
 *
 * WARNING: Vault stores secrets on-chain. Do not copy this pattern.
 *
 * KEY IDEA
 *   `private` only stops OTHER CONTRACTS from reading a variable.
 *   Every storage slot is public to anyone running a node:
 *     cast storage <address> <slot>      (Foundry)
 *     vm.load(address, slot)             (Foundry tests)
 *     eth_getStorageAt                   (JSON-RPC)
 *
 * STORAGE LAYOUT OF Vault (one slot = 32 bytes)
 *   slot 0      count                              (uint256 - full slot)
 *   slot 1      owner (20B) | isTrue (1B) | u16 (2B) (packed together)
 *   slot 2      password                           (bytes32)
 *   (none)      SOME_CONST                         (constants live in bytecode)
 *   slot 3..5   data[0..2]                         (fixed array, one slot each)
 *   slot 6      users.length                       (dynamic array)
 *               users[i] starts at keccak256(abi.encode(6)) + i * 2
 *               (each User struct takes 2 slots)
 *   slot 7      (empty marker for the mapping)
 *               idToUser[k] starts at keccak256(abi.encode(k, 7))
 *
 * THE FIX
 *   Never put secrets on-chain. Store only a hash (and use commit-reveal), or
 *   keep the secret off-chain entirely.
 */
contract Vault {
    uint256 public count = 123;
    address public owner = msg.sender;
    bool public isTrue = true;
    uint16 public u16 = 31;
    bytes32 private password;

    uint256 public constant SOME_CONST = 123;

    bytes32[3] public data;

    struct User {
        uint256 id;
        bytes32 password;
    }

    User[] private users;
    mapping(uint256 => User) private idToUser;

    constructor(bytes32 _password) {
        password = _password;
    }

    function addUser(bytes32 _password) public {
        User memory user = User({id: users.length, password: _password});
        users.push(user);
        idToUser[user.id] = user;
    }

    /// @dev Helper so students can check the slot math in tests.
    function getArrayLocation(uint256 slot, uint256 index, uint256 elementSize) public pure returns (uint256) {
        return uint256(keccak256(abi.encode(slot))) + (index * elementSize);
    }

    function getMapLocation(uint256 slot, uint256 key) public pure returns (uint256) {
        return uint256(keccak256(abi.encode(key, slot)));
    }
}
