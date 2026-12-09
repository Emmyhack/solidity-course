// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {Create2Factory, Wallet} from "../src/Create2.sol";
import {CloneFactory, CounterImplementation} from "../src/MinimalProxy.sol";
import {TestSlot} from "../src/StorageSlot.sol";
import {Proxy, CounterV1, CounterV2} from "../src/UpgradeableProxy.sol";
import {MultiCall, Counter} from "../src/MultiCall.sol";

/// @notice Tests for CREATE2, clones, storage slots, upgradeable proxy and multicall.
contract PatternsTest is Test {
    address alice = makeAddr("alice");

    // ------------------------------------------------------------ CREATE2
    function test_Create2_AddressKnownBeforeDeploy() public {
        Create2Factory factory = new Create2Factory();
        bytes32 salt = keccak256("my-salt");

        address predicted = factory.getAddress(factory.getBytecode(alice, 42), salt);
        assertEq(predicted.code.length, 0, "nothing there yet");

        address deployed = factory.deploy(salt, alice, 42);

        assertEq(deployed, predicted);
        assertEq(Wallet(deployed).owner(), alice);
    }

    function test_Create2_AssemblyVersionSameAddress() public {
        Create2Factory factory = new Create2Factory();
        bytes memory code = factory.getBytecode(alice, 1);
        bytes32 salt = bytes32(uint256(7));

        assertEq(factory.deployBytecode(code, salt), factory.getAddress(code, salt));

        vm.expectRevert("CREATE2 failed"); // same salt + same code -> address taken
        factory.deployBytecode(code, salt);
    }

    // ------------------------------------------------------------ minimal proxy
    function test_Clones_ShareCodeButNotStorage() public {
        CloneFactory factory = new CloneFactory();
        CounterImplementation impl = new CounterImplementation();

        CounterImplementation c1 = CounterImplementation(factory.clone(address(impl)));
        CounterImplementation c2 = CounterImplementation(factory.clone(address(impl)));

        assertEq(address(c1).code.length, 45, "EIP-1167 runtime is 45 bytes");

        c1.initialize(alice);
        c2.initialize(address(this));

        vm.prank(alice);
        c1.inc();
        c2.inc();
        c2.inc();

        assertEq(c1.count(), 1);
        assertEq(c2.count(), 2);
        assertEq(impl.count(), 0, "implementation storage untouched");

        vm.expectRevert("already initialized");
        c1.initialize(address(this));
    }

    // ------------------------------------------------------------ storage slot
    function test_WriteToAnySlot() public {
        TestSlot t = new TestSlot();
        t.writeSlot(alice);
        assertEq(t.getSlot(), alice);
        assertEq(vm.load(address(t), t.TEST_SLOT()), bytes32(uint256(uint160(alice))));
    }

    // ------------------------------------------------------------ upgradeable proxy
    function test_Proxy_UpgradeKeepsState() public {
        Proxy proxy = new Proxy(); // this test contract is admin
        proxy.upgradeTo(address(new CounterV1()));

        // Users (non-admin) are forwarded to the implementation
        vm.startPrank(alice);
        CounterV1(address(proxy)).inc();
        CounterV1(address(proxy)).inc();
        assertEq(CounterV1(address(proxy)).count(), 2);
        vm.stopPrank();

        proxy.upgradeTo(address(new CounterV2()));

        vm.startPrank(alice);
        assertEq(CounterV2(address(proxy)).count(), 2, "state survived upgrade");
        CounterV2(address(proxy)).dec();
        assertEq(CounterV2(address(proxy)).count(), 1);
        vm.stopPrank();
    }

    function test_Proxy_OnlyAdminCanUpgrade() public {
        Proxy proxy = new Proxy();
        proxy.upgradeTo(address(new CounterV1()));
        address v2 = address(new CounterV2());

        // For a non-admin, upgradeTo is forwarded to CounterV1, which has no such function
        vm.prank(alice);
        vm.expectRevert();
        proxy.upgradeTo(v2);
    }

    function test_Proxy_Eip1967Slot() public {
        Proxy proxy = new Proxy();
        address impl = address(new CounterV1());
        proxy.upgradeTo(impl);

        bytes32 slot = bytes32(uint256(keccak256("eip1967.proxy.implementation")) - 1);
        assertEq(address(uint160(uint256(vm.load(address(proxy), slot)))), impl);
    }

    // ------------------------------------------------------------ multicall
    function test_MultiCall_BatchReads() public {
        Counter counter = new Counter();
        vm.prank(alice);
        counter.inc(5);

        address[] memory targets = new address[](2);
        bytes[] memory data = new bytes[](2);
        targets[0] = address(counter);
        targets[1] = address(counter);
        data[0] = abi.encodeCall(Counter.getCount, (alice));
        data[1] = abi.encodeCall(Counter.blockNumber, ());

        bytes[] memory results = new MultiCall().multiCall(targets, data);

        assertEq(abi.decode(results[0], (uint256)), 5);
        assertEq(abi.decode(results[1], (uint256)), block.number);
    }

    function test_MultiDelegatecall_PreservesSender() public {
        Counter counter = new Counter();
        bytes[] memory data = new bytes[](3);
        data[0] = abi.encodeCall(Counter.inc, (1));
        data[1] = abi.encodeCall(Counter.inc, (2));
        data[2] = abi.encodeCall(Counter.inc, (3));

        vm.prank(alice);
        bytes[] memory results = counter.multiDelegatecall(data);

        assertEq(counter.countOf(alice), 6, "all three credited to alice, not the contract");
        assertEq(abi.decode(results[2], (uint256)), 6);
    }
}
