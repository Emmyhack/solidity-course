// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {TransientCallbackDemo, ICallback, TransientAssembly, StorageLock, TransientLock} from "../src/TransientStorage.sol";
import {Logic, Caller} from "../src/Delegatecall.sol";
import {FunctionSelector, AbiEncode, AbiDecode, IERC20} from "../src/AbiAndSelectors.sol";
import {AssemblyBasics} from "../src/AssemblyBasics.sol";
import {Shop, Price, Quantity} from "../src/UserDefinedValueTypes.sol";
import {Bitwise, BitmapClaims} from "../src/Bitwise.sol";
import {GasGolf} from "../src/GasGolf.sol";

/// @notice Tests for transient storage, delegatecall, ABI, assembly, UDVTs, bitwise and gas golf.
contract LowLevelTest is Test, ICallback {
    // ------------------------------------------------------------ transient storage
    TransientCallbackDemo demo;
    address seenInCallback;

    // Deployed in setUp() so that gas measurements below start with COLD storage,
    // like a real transaction. (Slots written earlier in the same tx are warm and cheap.)
    StorageLock storageLock;
    TransientLock transientLock;
    GasGolf naive;
    GasGolf optimized;

    function setUp() public {
        storageLock = new StorageLock();
        transientLock = new TransientLock();
        naive = new GasGolf();
        optimized = new GasGolf();
    }

    function callback() external {
        // Still inside the same transaction -> the transient value is visible
        seenInCallback = demo.getLastCaller();
    }

    function test_Transient_VisibleAcrossCallsInSameTx() public {
        demo = new TransientCallbackDemo();
        demo.run();
        assertEq(seenInCallback, address(this));
    }

    function test_Transient_AssemblyTstoreTload() public {
        TransientAssembly t = new TransientAssembly();
        t.set(42);
        // A Foundry test function runs as ONE transaction, so the value is still here.
        // In a new transaction it would read 0 (try `forge test --isolate`).
        assertEq(t.get(), 42);
    }

    function test_Transient_LockIsCheaperThanStorageLock() public {
        uint256 g0 = gasleft();
        storageLock.inc();
        uint256 storageGas = g0 - gasleft();

        g0 = gasleft();
        transientLock.inc();
        uint256 transientGas = g0 - gasleft();

        emit log_named_uint("storage lock gas  ", storageGas);
        emit log_named_uint("transient lock gas", transientGas);
        assertLt(transientGas, storageGas);
    }

    // ------------------------------------------------------------ delegatecall
    function test_Delegatecall_WritesCallerStorage() public {
        Logic logic = new Logic();
        Caller caller = new Caller();

        caller.setVarsDelegateCall{value: 1 ether}(address(logic), 7);

        assertEq(caller.num(), 7, "caller storage updated");
        assertEq(caller.sender(), address(this), "msg.sender preserved");
        assertEq(caller.value(), 1 ether, "msg.value preserved");
        assertEq(logic.num(), 0, "logic storage untouched");
    }

    function test_Call_WritesCalleeStorage() public {
        Logic logic = new Logic();
        Caller caller = new Caller();

        caller.setVarsCall(address(logic), 7);

        assertEq(logic.num(), 7);
        assertEq(logic.sender(), address(caller), "msg.sender is the caller contract");
        assertEq(caller.num(), 0);
    }

    // ------------------------------------------------------------ ABI
    function test_Abi_SelectorsAndEncodingsMatch() public {
        assertEq(new FunctionSelector().getSelector("transfer(address,uint256)"), bytes4(0xa9059cbb));
        assertEq(IERC20.transfer.selector, bytes4(0xa9059cbb));

        AbiEncode enc = new AbiEncode();
        bytes memory a = enc.encodeWithSignature(address(1), 100);
        assertEq(a, enc.encodeWithSelector(address(1), 100));
        assertEq(a, enc.encodeCall(address(1), 100));
        assertEq(a.length, 4 + 32 + 32);
    }

    function test_Abi_EncodePackedCollision() public {
        AbiEncode enc = new AbiEncode();
        assertTrue(enc.packedCollision(), "encodePacked collides");
        assertFalse(enc.encodeNoCollision(), "abi.encode does not");
    }

    function test_Abi_DecodeRoundTrip() public {
        AbiDecode dec = new AbiDecode();
        uint256[] memory arr = new uint256[](3);
        arr[0] = 1;
        arr[1] = 2;
        arr[2] = 3;
        AbiDecode.MyStruct memory s = AbiDecode.MyStruct("alice", [uint256(4), 5]);

        (uint256 x, address addr, uint256[] memory arrOut, AbiDecode.MyStruct memory sOut) =
            dec.decode(dec.encode(9, address(this), arr, s));

        assertEq(x, 9);
        assertEq(addr, address(this));
        assertEq(arrOut, arr);
        assertEq(sOut.name, "alice");
        assertEq(sOut.nums[1], 5);
    }

    // ------------------------------------------------------------ assembly
    function test_Assembly() public {
        AssemblyBasics asm_ = new AssemblyBasics();
        assertEq(asm_.yulVariable(), 579);
        assertEq(asm_.min(3, 8), 3);
        assertTrue(asm_.isZero(0));
        assertEq(asm_.sumTo(10), 45);
        assertEq(asm_.safeAdd(1, 2), 3);
        assertEq(asm_.safeMul(6, 7), 42);
        assertGt(asm_.codeSizeOf(address(asm_)), 0);

        vm.expectRevert(AssemblyBasics.Overflow.selector);
        asm_.safeAdd(type(uint256).max, 1);

        vm.expectRevert();
        asm_.safeMul(type(uint256).max, 2);

        vm.expectRevert(abi.encodeWithSelector(AssemblyBasics.InsufficientBalance.selector, 1, 5));
        asm_.checkBalance(1, 5);
    }

    // ------------------------------------------------------------ user defined value types
    function test_UDVT() public {
        Shop shop = new Shop();
        shop.setPrice(1, Price.wrap(10));
        shop.setPrice(2, Price.wrap(10));

        assertEq(shop.cost(1, Quantity.wrap(3)), 30);
        assertEq(Price.unwrap(shop.bundlePrice(1, 2)), 20);
        assertTrue(shop.samePrice(1, 2));

        (uint128 hi, uint128 lo) = shop.packDemo(7, 9);
        assertEq(hi, 7);
        assertEq(lo, 9);
    }

    // ------------------------------------------------------------ bitwise
    function test_Bitwise() public {
        Bitwise b = new Bitwise();
        assertEq(b.and(12, 10), 8); // 1100 & 1010 = 1000
        assertEq(b.or(12, 10), 14); // 1110
        assertEq(b.xor(12, 10), 6); // 0110
        assertEq(b.not(0), 255);
        assertEq(b.shiftLeft(1, 3), 8);
        assertEq(b.shiftRight(8, 3), 1);
        assertEq(b.getLastNBits(13, 3), 5); // 1101 -> 101
        assertEq(b.mostSignificantBit(1), 0);
        assertEq(b.mostSignificantBit(2 ** 200 + 5), 200);
    }

    function testFuzz_MostSignificantBit(uint8 bit) public {
        Bitwise b = new Bitwise();
        assertEq(b.mostSignificantBit(uint256(1) << bit), bit);
    }

    function test_BitmapClaims() public {
        BitmapClaims c = new BitmapClaims();
        c.setClaimed(3);
        c.setClaimed(300); // second storage word
        assertTrue(c.isClaimed(3));
        assertTrue(c.isClaimed(300));
        assertFalse(c.isClaimed(4));

        vm.expectRevert("Already claimed");
        c.setClaimed(3);
    }

    // ------------------------------------------------------------ gas golf
    function test_GasGolf() public {
        uint256[] memory nums = new uint256[](6);
        (nums[0], nums[1], nums[2], nums[3], nums[4], nums[5]) = (1, 2, 3, 4, 5, 100);

        uint256 g0 = gasleft();
        naive.sumIfEvenAndLessThan99_Naive(nums);
        uint256 naiveGas = g0 - gasleft();

        g0 = gasleft();
        optimized.sumIfEvenAndLessThan99_Optimized(nums);
        uint256 optimizedGas = g0 - gasleft();

        emit log_named_uint("naive gas    ", naiveGas);
        emit log_named_uint("optimized gas", optimizedGas);

        assertEq(naive.total(), 6);
        assertEq(optimized.total(), 6);
        assertLt(optimizedGas, naiveGas);
    }
}
