// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {StorageSlot} from "./StorageSlot.sol";

/**
 * @title Transparent Upgradeable Proxy (EIP-1967)
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/app/upgradeable-proxy/), MIT.
 *
 *   user ---> Proxy (storage, address never changes) --delegatecall--> CounterV1
 *                                                      after upgrade --> CounterV2
 *
 * WHY THESE DESIGN CHOICES
 *   1. EIP-1967 slots: `implementation` and `admin` are stored at
 *      pseudo-random slots, so they never collide with CounterV1's slot 0, 1 ...
 *   2. "Transparent" rule: the admin can ONLY call admin functions; everyone
 *      else is ALWAYS forwarded. This removes selector clashes between the
 *      proxy's functions and the logic's functions.
 *   3. The fallback uses assembly so it can return or revert with ANY data.
 *
 * UPGRADE RULES (break these and you corrupt state)
 *   - Only APPEND new state variables in V2; never reorder or remove.
 *   - Logic contracts use `initialize()` instead of constructors.
 *
 * Production code: OpenZeppelin TransparentUpgradeableProxy or UUPSUpgradeable.
 */
contract Proxy {
    // bytes32(uint256(keccak256("eip1967.proxy.implementation")) - 1)
    bytes32 private constant IMPLEMENTATION_SLOT = 0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;
    // bytes32(uint256(keccak256("eip1967.proxy.admin")) - 1)
    bytes32 private constant ADMIN_SLOT = 0xb53127684a568b3173ae13b9f8a6016e243e63b6e8ee1178d6a717850b5d6103;

    event Upgraded(address indexed implementation);

    constructor() {
        _setAdmin(msg.sender);
    }

    modifier ifAdmin() {
        if (msg.sender == _getAdmin()) {
            _;
        } else {
            _fallback();
        }
    }

    // ------------------------------------------------ admin interface
    function changeAdmin(address _admin) external ifAdmin {
        _setAdmin(_admin);
    }

    function upgradeTo(address _implementation) external ifAdmin {
        _setImplementation(_implementation);
    }

    function admin() external ifAdmin returns (address) {
        return _getAdmin();
    }

    function implementation() external ifAdmin returns (address) {
        return _getImplementation();
    }

    // ------------------------------------------------ user interface
    fallback() external payable {
        _fallback();
    }

    receive() external payable {
        _fallback();
    }

    function _fallback() private {
        _delegate(_getImplementation());
    }

    function _delegate(address _implementation) private {
        assembly {
            // copy calldata to memory at 0
            calldatacopy(0, 0, calldatasize())
            // delegatecall(gas, address, argsOffset, argsSize, retOffset, retSize)
            let result := delegatecall(gas(), _implementation, 0, calldatasize(), 0, 0)
            // copy whatever came back
            returndatacopy(0, 0, returndatasize())
            switch result
            case 0 { revert(0, returndatasize()) }
            default { return(0, returndatasize()) }
        }
    }

    // ------------------------------------------------ slot helpers
    function _getAdmin() private view returns (address) {
        return StorageSlot.getAddressSlot(ADMIN_SLOT).value;
    }

    function _setAdmin(address _admin) private {
        require(_admin != address(0), "admin = zero address");
        StorageSlot.getAddressSlot(ADMIN_SLOT).value = _admin;
    }

    function _getImplementation() private view returns (address) {
        return StorageSlot.getAddressSlot(IMPLEMENTATION_SLOT).value;
    }

    function _setImplementation(address _implementation) private {
        require(_implementation.code.length > 0, "implementation is not a contract");
        StorageSlot.getAddressSlot(IMPLEMENTATION_SLOT).value = _implementation;
        emit Upgraded(_implementation);
    }
}

contract CounterV1 {
    uint256 public count;

    function inc() external {
        count += 1;
    }
}

contract CounterV2 {
    uint256 public count; // same slot 0 as V1 - state is kept

    function inc() external {
        count += 1;
    }

    function dec() external {
        count -= 1;
    }
}
