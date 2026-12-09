// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {FindThisHash, FindThisHashCommitReveal} from "../src/FrontRunning.sol";

/// @notice Lesson 11. Foundry has no mempool, so we act it out: Eve's copied
///         transaction is simply executed before Alice's.
contract FrontRunningTest is Test {
    address alice = makeAddr("alice");
    address eve = makeAddr("eve");

    function test_EveCopiesAliceAnswer() public {
        FindThisHash game = new FindThisHash{value: 10 ether}();

        // Eve sees Alice's pending solve("Ethereum") and resends it with a higher fee
        vm.prank(eve);
        game.solve("Ethereum");

        vm.prank(alice);
        vm.expectRevert("Failed to send Ether"); // contract is already empty
        game.solve("Ethereum");

        assertEq(eve.balance, 10 ether);
    }

    function test_CommitRevealStopsCopying() public {
        FindThisHashCommitReveal game = new FindThisHashCommitReveal{value: 10 ether}();
        bytes32 secret = keccak256("alice-secret");
        bytes32 aliceCommit = game.getHash(alice, "Ethereum", secret);

        // Block 1: Alice commits; Eve copies the commit hash exactly
        vm.prank(alice);
        game.commitSolution(aliceCommit);
        vm.prank(eve);
        game.commitSolution(aliceCommit);

        vm.roll(block.number + 1);

        // Eve front-runs Alice's reveal with the same data -> hash includes ALICE's address
        vm.prank(eve);
        vm.expectRevert("Hash mismatch");
        game.revealSolution("Ethereum", secret);

        vm.prank(alice);
        game.revealSolution("Ethereum", secret);
        assertEq(game.winner(), alice);
        assertEq(alice.balance, 10 ether);
    }

    function test_RevealInSameBlockRejected() public {
        FindThisHashCommitReveal game = new FindThisHashCommitReveal{value: 10 ether}();
        bytes32 secret = keccak256("s");
        vm.startPrank(alice);
        game.commitSolution(game.getHash(alice, "Ethereum", secret));
        vm.expectRevert("Reveal in a later block");
        game.revealSolution("Ethereum", secret);
        vm.stopPrank();
    }
}
