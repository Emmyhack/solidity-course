// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test, stdError} from "forge-std/Test.sol";
import {TimeLock, TimeLockFixed, OverflowAttack} from "../src/ArithmeticOverflow.sol";

contract ArithmeticOverflowTest is Test {
    function test_UncheckedOverflowSkipsLock() public {
        TimeLock timeLock = new TimeLock();
        OverflowAttack attack = new OverflowAttack(address(timeLock));

        attack.attack{value: 1 ether}();

        assertEq(address(attack).balance, 1 ether, "withdrew before the 1 week lock");
    }

    function test_CheckedMathReverts() public {
        TimeLockFixed timeLock = new TimeLockFixed();
        OverflowAttack attack = new OverflowAttack(address(timeLock));

        vm.expectRevert(stdError.arithmeticError); // Panic(0x11)
        attack.attack{value: 1 ether}();
    }
}
