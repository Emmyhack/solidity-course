// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {VerifySignature} from "../src/VerifySignature.sol";
import {MerkleAirdrop, MerkleProof} from "../src/MerkleAirdrop.sol";
import {ERC20Permit, GaslessTokenTransfer} from "../src/GaslessTokenTransfer.sol";

/// @notice Tests for signatures, Merkle proofs and EIP-712 permits.
contract CryptoTest is Test {
    // ------------------------------------------------------------ signatures
    function test_VerifySignature() public {
        VerifySignature v = new VerifySignature();
        (address signer, uint256 pk) = makeAddrAndKey("signer");
        address to = makeAddr("to");

        bytes32 hash = v.getMessageHash(to, 123, "coffee and donuts", 1);
        (uint8 sv, bytes32 r, bytes32 s) = vm.sign(pk, v.getEthSignedMessageHash(hash));
        bytes memory sig = abi.encodePacked(r, s, sv);

        assertTrue(v.verify(signer, to, 123, "coffee and donuts", 1, sig));
        assertFalse(v.verify(signer, to, 999, "coffee and donuts", 1, sig), "different amount");
        assertFalse(v.verify(signer, to, 123, "coffee and donuts", 2, sig), "different nonce");
    }

    function test_VerifySignature_RejectsMalleableS() public {
        VerifySignature v = new VerifySignature();
        (, uint256 pk) = makeAddrAndKey("signer");
        bytes32 digest = v.getEthSignedMessageHash(keccak256("msg"));
        (uint8 sv, bytes32 r, bytes32 s) = vm.sign(pk, digest);

        // Flip to the "other" valid signature: s' = n - s, v' = 27/28 swapped
        uint256 n = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141;
        bytes32 s2 = bytes32(n - uint256(s));
        uint8 v2 = sv == 27 ? 28 : 27;

        vm.expectRevert("Malleable signature");
        v.recoverSigner(digest, abi.encodePacked(r, s2, v2));
    }

    // ------------------------------------------------------------ merkle airdrop
    function test_MerkleAirdrop() public {
        address[4] memory users = [makeAddr("u0"), makeAddr("u1"), makeAddr("u2"), makeAddr("u3")];
        uint256[4] memory amounts = [uint256(1 ether), 2 ether, 3 ether, 4 ether];

        // Build the tree. In real projects this is done off-chain (e.g. OpenZeppelin merkle-tree JS lib).
        MerkleAirdrop helper = new MerkleAirdrop(bytes32(0));
        bytes32[4] memory leaves;
        for (uint256 i; i < 4; i++) {
            leaves[i] = helper.leaf(users[i], amounts[i]);
        }
        bytes32 h01 = MerkleProof.hashPair(leaves[0], leaves[1]);
        bytes32 h23 = MerkleProof.hashPair(leaves[2], leaves[3]);
        bytes32 root = MerkleProof.hashPair(h01, h23);

        MerkleAirdrop airdrop = new MerkleAirdrop{value: 10 ether}(root);

        // Proof for user 2 = [leaf3, h01]
        bytes32[] memory proof = new bytes32[](2);
        proof[0] = leaves[3];
        proof[1] = h01;

        vm.prank(users[2]);
        airdrop.claim(3 ether, proof);
        assertEq(users[2].balance, 3 ether);

        vm.prank(users[2]);
        vm.expectRevert("Already claimed");
        airdrop.claim(3 ether, proof);

        // Wrong amount -> different leaf -> invalid
        vm.prank(users[3]);
        vm.expectRevert("Invalid proof");
        airdrop.claim(100 ether, proof);
    }

    // ------------------------------------------------------------ gasless transfer
    function test_GaslessTransfer() public {
        ERC20Permit token = new ERC20Permit("Permit Token", "PTK");
        GaslessTokenTransfer gasless = new GaslessTokenTransfer();
        (address sender, uint256 pk) = makeAddrAndKey("sender");
        address receiver = makeAddr("receiver");
        address relayer = makeAddr("relayer");

        token.mint(sender, 1000);
        uint256 amount = 900;
        uint256 fee = 10;
        uint256 deadline = block.timestamp + 1 hours;

        // Sender signs off-chain - no gas, no ETH needed
        bytes32 structHash = keccak256(
            abi.encode(token.PERMIT_TYPEHASH(), sender, address(gasless), amount + fee, token.nonces(sender), deadline)
        );
        bytes32 digest = keccak256(abi.encodePacked("\x19\x01", token.DOMAIN_SEPARATOR(), structHash));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(pk, digest);

        // Relayer submits and pays gas
        vm.prank(relayer);
        gasless.send(address(token), sender, receiver, amount, fee, deadline, v, r, s);

        assertEq(token.balanceOf(sender), 90);
        assertEq(token.balanceOf(receiver), 900);
        assertEq(token.balanceOf(relayer), 10);
        assertEq(sender.balance, 0, "sender never needed ETH");

        // Replaying the same signature fails: nonce has moved on
        vm.prank(relayer);
        vm.expectRevert("INVALID_SIGNER");
        gasless.send(address(token), sender, receiver, amount, fee, deadline, v, r, s);
    }
}
