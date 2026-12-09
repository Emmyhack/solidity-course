// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {Vault} from "../src/AccessingPrivateData.sol";

contract AccessingPrivateDataTest is Test {
    Vault vault;
    bytes32 constant SECRET = "my-super-secret";

    function setUp() public {
        vault = new Vault(SECRET);
        vault.addUser("alice-password");
        vault.addUser("bob-password");
    }

    function test_ReadPrivatePassword() public view {
        // slot 2 = password. Same as: cast storage <vault> 2
        bytes32 leaked = vm.load(address(vault), bytes32(uint256(2)));
        assertEq(leaked, SECRET);
    }

    function test_ReadPackedSlot() public view {
        // slot 1 = owner (20 bytes) | isTrue (1 byte) | u16 (2 bytes), right-aligned
        uint256 slot1 = uint256(vm.load(address(vault), bytes32(uint256(1))));
        assertEq(address(uint160(slot1)), address(this), "owner");
        assertEq((slot1 >> 160) & 0xff, 1, "isTrue");
        assertEq((slot1 >> 168) & 0xffff, 31, "u16");
    }

    function test_ReadPrivateDynamicArray() public view {
        // users.length lives in slot 6
        assertEq(uint256(vm.load(address(vault), bytes32(uint256(6)))), 2);

        // users[1].password = keccak256(6) + 1 * 2 (struct size) + 1 (2nd field)
        uint256 loc = vault.getArrayLocation(6, 1, 2) + 1;
        assertEq(vm.load(address(vault), bytes32(loc)), bytes32("bob-password"));
    }

    function test_ReadPrivateMapping() public view {
        // idToUser[0].password = keccak256(abi.encode(0, 7)) + 1
        uint256 loc = vault.getMapLocation(7, 0) + 1;
        assertEq(vm.load(address(vault), bytes32(loc)), bytes32("alice-password"));
    }
}
