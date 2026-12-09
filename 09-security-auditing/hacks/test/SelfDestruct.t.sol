// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {EtherGame, EtherGameFixed, SelfDestructAttack} from "../src/SelfDestruct.sol";

contract SelfDestructTest is Test {
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        deal(alice, 10 ether);
        deal(bob, 10 ether);
    }

    function test_ForcedEtherBreaksGame() public {
        EtherGame game = new EtherGame();
        vm.prank(alice);
        game.deposit{value: 1 ether}();
        vm.prank(bob);
        game.deposit{value: 1 ether}();

        SelfDestructAttack attack = new SelfDestructAttack(address(game));
        attack.attack{value: 5 ether}(); // game balance is now 7 ETH, no winner

        assertEq(address(game).balance, 7 ether);

        vm.prank(alice);
        vm.expectRevert("Game is over");
        game.deposit{value: 1 ether}();

        assertEq(game.winner(), address(0), "nobody can ever win - funds locked");
    }

    function test_FixedGameIgnoresForcedEther() public {
        EtherGameFixed game = new EtherGameFixed();
        SelfDestructAttack attack = new SelfDestructAttack(address(game));
        attack.attack{value: 5 ether}();

        for (uint256 i = 0; i < 6; i++) {
            vm.prank(alice);
            game.deposit{value: 1 ether}();
        }
        vm.prank(bob);
        game.deposit{value: 1 ether}(); // 7th real deposit wins

        assertEq(game.winner(), bob);
    }
}
