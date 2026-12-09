// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test, Vm} from "forge-std/Test.sol";
import {GuessTheRandomNumber, RandomnessAttack} from "../src/Randomness.sol";
import {KingOfEther, KingOfEtherFixed, DenialOfServiceAttack, IKing} from "../src/DenialOfService.sol";
import {Wallet, WalletFixed, TxOriginAttack, IWallet} from "../src/TxOriginPhishing.sol";
import {Foo, FooSafe, Mal} from "../src/HidingMaliciousCode.sol";
import {Bank, Logger, HoneyPot, HoneypotAttack} from "../src/Honeypot.sol";
import {Roulette} from "../src/BlockTimestamp.sol";
import {Target, FailedAttack, ContractSizeAttack} from "../src/ContractSize.sol";

/// @notice Lessons 06-10, 12 and 14.
contract MiscHacksTest is Test {
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");
    address eve = makeAddr("eve");

    // ---------------------------------------------------------- 06 Randomness
    function test_Randomness_AttackerAlwaysGuesses() public {
        vm.roll(100);
        vm.warp(1_700_000_000);
        GuessTheRandomNumber game = new GuessTheRandomNumber{value: 1 ether}();
        RandomnessAttack attack = new RandomnessAttack();

        attack.attack(game);
        assertEq(address(attack).balance, 1 ether);
    }

    // ---------------------------------------------------------- 07 Denial of Service
    function test_DoS_AttackerBecomesPermanentKing() public {
        KingOfEther king = new KingOfEther();
        _dosScenario(IKing(address(king)));

        vm.prank(bob);
        vm.expectRevert("Failed to send Ether");
        king.claimThrone{value: 5 ether}();
    }

    function test_DoS_PullPaymentsFix() public {
        KingOfEtherFixed king = new KingOfEtherFixed();
        DenialOfServiceAttack attack = _dosScenario(IKing(address(king)));

        vm.prank(bob);
        king.claimThrone{value: 5 ether}(); // works: refund is only credited
        assertEq(king.king(), bob);
        assertEq(king.pendingWithdrawals(address(attack)), 2 ether);

        vm.prank(alice);
        king.withdraw();
        assertEq(alice.balance, 10 ether, "alice got her 1 ETH back");
    }

    function _dosScenario(IKing king) internal returns (DenialOfServiceAttack attack) {
        deal(alice, 10 ether);
        deal(bob, 10 ether);
        vm.prank(alice);
        king.claimThrone{value: 1 ether}();
        attack = new DenialOfServiceAttack(king);
        attack.attack{value: 2 ether}();
    }

    // ---------------------------------------------------------- 08 tx.origin
    function test_TxOrigin_PhishingDrainsWallet() public {
        deal(alice, 10 ether);
        vm.prank(alice);
        Wallet wallet = new Wallet{value: 10 ether}();
        vm.prank(eve);
        TxOriginAttack attack = new TxOriginAttack(IWallet(address(wallet)));

        // Alice is tricked into calling the attacker's contract
        vm.prank(alice, alice); // msg.sender = alice, tx.origin = alice
        attack.claimAirdrop();

        assertEq(eve.balance, 10 ether);
    }

    function test_TxOrigin_MsgSenderFix() public {
        deal(alice, 10 ether);
        vm.prank(alice);
        WalletFixed wallet = new WalletFixed{value: 10 ether}();
        vm.prank(eve);
        TxOriginAttack attack = new TxOriginAttack(IWallet(address(wallet)));

        vm.prank(alice, alice);
        vm.expectRevert("Not owner");
        attack.claimAirdrop();
    }

    // ---------------------------------------------------------- 09 Hiding malicious code
    event Log(string message);

    function test_HiddenCode_FooActuallyCallsMal() public {
        Foo foo = new Foo(address(new Mal()));

        vm.expectEmit();
        emit Log("Mal was called");
        foo.callBar();
    }

    function test_HiddenCode_SafeFooCallsBar() public {
        FooSafe foo = new FooSafe();

        vm.expectEmit();
        emit Log("Bar was called");
        foo.callBar();
    }

    // ---------------------------------------------------------- 10 Honeypot
    function test_Honeypot_AttackerFundsAreTrapped() public {
        Bank bank = new Bank(Logger(address(new HoneyPot())));
        deal(alice, 1 ether);
        vm.prank(alice);
        bank.deposit{value: 1 ether}();

        HoneypotAttack attack = new HoneypotAttack(bank);
        vm.expectRevert();
        attack.attack{value: 1 ether}();
    }

    function test_Honeypot_EvenHonestWithdrawFails() public {
        Bank bank = new Bank(Logger(address(new HoneyPot())));
        deal(alice, 1 ether);
        vm.startPrank(alice);
        bank.deposit{value: 1 ether}();
        vm.expectRevert("It's a trap");
        bank.withdraw(1 ether);
        vm.stopPrank();
    }

    // ---------------------------------------------------------- 12 Block timestamp
    function test_Timestamp_ProducerPicksWinningTime() public {
        Roulette roulette = new Roulette{value: 10 ether}();
        deal(eve, 10 ether);

        vm.warp(1_700_000_010); // a timestamp divisible by 15
        assertEq(block.timestamp % 15, 0);

        vm.prank(eve);
        roulette.spin{value: 10 ether}();
        assertEq(eve.balance, 20 ether);
    }

    // ---------------------------------------------------------- 14 Contract size
    function test_ContractSize_ConstructorBypassesCheck() public {
        Target target = new Target();

        FailedAttack failed = new FailedAttack();
        vm.expectRevert("no contract allowed");
        failed.pwn(address(target));

        ContractSizeAttack attack = new ContractSizeAttack(address(target));
        assertFalse(attack.isContractDuringConstructor());
        assertTrue(target.pwned());
    }
}
