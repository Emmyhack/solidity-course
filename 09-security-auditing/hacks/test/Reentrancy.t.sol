// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {EtherStore, EtherStoreFixed, ReentrancyAttack} from "../src/Reentrancy.sol";

contract ReentrancyTest is Test {
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");
    address eve = makeAddr("eve");

    function _fund(address store) internal {
        deal(alice, 1 ether);
        deal(bob, 1 ether);
        deal(eve, 1 ether);
        vm.prank(alice);
        EtherStore(store).deposit{value: 1 ether}();
        vm.prank(bob);
        EtherStore(store).deposit{value: 1 ether}();
    }

    function test_AttackDrainsVulnerableStore() public {
        EtherStore store = new EtherStore();
        _fund(address(store));
        ReentrancyAttack attack = new ReentrancyAttack(address(store));

        vm.prank(eve);
        attack.attack{value: 1 ether}();

        assertEq(address(store).balance, 0, "store drained");
        assertEq(address(attack).balance, 3 ether, "attacker took everyone's Ether");
    }

    function test_FixedStoreBlocksAttack() public {
        EtherStoreFixed store = new EtherStoreFixed();
        _fund(address(store));
        ReentrancyAttack attack = new ReentrancyAttack(address(store));

        // The re-entrant withdraw reverts, so the refund call fails
        vm.prank(eve);
        vm.expectRevert("Failed to send Ether");
        attack.attack{value: 1 ether}();

        assertEq(address(store).balance, 2 ether, "honest deposits are safe");
    }

    function test_FixedStoreNormalWithdraw() public {
        EtherStoreFixed store = new EtherStoreFixed();
        _fund(address(store));

        vm.prank(alice);
        store.withdraw();
        assertEq(alice.balance, 1 ether);
    }
}
