// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Write to Any Slot
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/app/write-to-any-slot/), MIT.
 *
 * Solidity normally gives state variables slots 0, 1, 2 ... in order.
 * With assembly, a storage pointer can point at ANY slot. Proxies use this
 * to keep their own variables (implementation, admin) far away from the
 * logic contract's variables, so they can never collide.
 *
 *   EIP-1967 slot  = bytes32(uint256(keccak256("eip1967.proxy.implementation")) - 1)
 *   (the "- 1" makes sure no known preimage exists for the slot)
 *
 * Production code: OpenZeppelin `StorageSlot`. For the namespaced storage
 * of larger structs, see ERC-7201.
 */
library StorageSlot {
    struct AddressSlot {
        address value;
    }

    struct Uint256Slot {
        uint256 value;
    }

    function getAddressSlot(bytes32 slot) internal pure returns (AddressSlot storage r) {
        assembly {
            r.slot := slot
        }
    }

    function getUint256Slot(bytes32 slot) internal pure returns (Uint256Slot storage r) {
        assembly {
            r.slot := slot
        }
    }
}

contract TestSlot {
    bytes32 public constant TEST_SLOT = keccak256("TEST_SLOT");

    function getSlot() external view returns (address) {
        return StorageSlot.getAddressSlot(TEST_SLOT).value;
    }

    function writeSlot(address _addr) external {
        StorageSlot.getAddressSlot(TEST_SLOT).value = _addr;
    }
}
