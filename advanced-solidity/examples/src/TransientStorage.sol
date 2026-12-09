// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Transient Storage (EIP-1153)
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/transient-storage/), MIT.
 *
 * WHAT IT IS
 *   A third data area next to storage and memory:
 *
 *                   lifetime                     cost (warm write)
 *     storage       forever                      ~2,900 - 20,000 gas (SSTORE)
 *     transient     until the TRANSACTION ends   ~100 gas (TSTORE)
 *     memory        until the CALL ends          ~3 gas
 *
 *   Unlike memory, transient data is shared across all calls and contracts
 *   in one transaction. Unlike storage, it is wiped when the transaction ends.
 *
 * HOW TO USE IT
 *   - Solidity >= 0.8.28:  `uint256 transient x;`  (value types only)
 *   - Any 0.8.24+ version: inline assembly `tstore(slot, v)` / `tload(slot)`
 *   - Requires an EVM version >= cancun.
 *
 * TYPICAL USES
 *   Re-entrancy locks, passing data into callbacks (Uniswap V4 flash
 *   accounting), and per-transaction approvals.
 *
 * WARNING
 *   Transient values are NOT reset between calls in the same transaction.
 *   Clear them yourself when they are no longer needed.
 */

/// @dev Stores the caller in transient storage, then calls back into msg.sender.
contract TransientCallbackDemo {
    address transient lastCaller; // Solidity 0.8.28 syntax

    function run() external {
        lastCaller = msg.sender;
        ICallback(msg.sender).callback();
    }

    function getLastCaller() external view returns (address) {
        return lastCaller;
    }
}

interface ICallback {
    function callback() external;
}

/// @dev Same idea using inline assembly - works on any 0.8.24+ compiler.
contract TransientAssembly {
    bytes32 private constant SLOT = keccak256("example.transient.value");

    function set(uint256 v) external {
        bytes32 slot = SLOT;
        assembly {
            tstore(slot, v)
        }
    }

    function get() external view returns (uint256 v) {
        bytes32 slot = SLOT;
        assembly {
            v := tload(slot)
        }
    }
}

/// @dev Classic storage-based lock, for gas comparison.
contract StorageLock {
    uint256 private locked = 1;
    uint256 public count;

    modifier lock() {
        require(locked == 1, "locked");
        locked = 2;
        _;
        locked = 1;
    }

    function inc() external lock {
        count++;
    }
}

/// @dev Same lock in transient storage. Cheaper, and needs no reset between txs.
contract TransientLock {
    bool transient locked;
    uint256 public count;

    modifier lock() {
        require(!locked, "locked");
        locked = true;
        _;
        locked = false;
    }

    function inc() external lock {
        count++;
    }
}
