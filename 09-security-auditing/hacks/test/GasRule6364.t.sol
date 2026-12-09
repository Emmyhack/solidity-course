// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {GasRelayer, GasRefunder} from "../src/GasRule6364.sol";

contract GasRule6364Test is Test {
    GasRelayer relayer;
    GasRefunder refunder;
    address eve = makeAddr("eve");

    uint256 constant HUGE_GAS = 500_000_000; // must fit under the test's gas limit

    function setUp() public {
        relayer = new GasRelayer();
        refunder = new GasRefunder();
        refunder.setAuth(address(relayer), true);
        deal(address(refunder), 100 ether);
    }

    function test_HugeGasLimitInflatesRefund() public {
        vm.prank(eve);
        relayer.f{gas: HUGE_GAS}(address(refunder));

        // Real gas used is a few thousand, yet Eve is refunded ~HUGE_GAS / 64 (~7.8 million)
        assertGt(eve.balance, HUGE_GAS / 100);
    }

    function test_FixedRefundIsSmall() public {
        vm.prank(eve);
        relayer.fFixed{gas: HUGE_GAS}(address(refunder));

        assertLt(eve.balance, 100_000, "refund is close to the real gas used");
    }
}
