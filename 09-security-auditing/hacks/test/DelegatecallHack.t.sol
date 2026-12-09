// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {
    Lib, HackMe, DelegatecallAttack1, Lib2, HackMe2, DelegatecallAttack2
} from "../src/DelegatecallHack.sol";

contract DelegatecallHackTest is Test {
    function test_Case1_ForwardedCalldataTakesOwnership() public {
        HackMe hackMe = new HackMe(new Lib());
        assertEq(hackMe.owner(), address(this));

        DelegatecallAttack1 attack = new DelegatecallAttack1(address(hackMe));
        attack.attack();

        assertEq(hackMe.owner(), address(attack));
    }

    function test_Case2_StorageLayoutMismatch() public {
        HackMe2 hackMe = new HackMe2(address(new Lib2()));
        DelegatecallAttack2 attack = new DelegatecallAttack2(hackMe);

        attack.attack();

        assertEq(hackMe.lib(), address(attack), "step 1: lib slot overwritten");
        assertEq(hackMe.owner(), address(attack), "step 2: owner taken");
    }
}
