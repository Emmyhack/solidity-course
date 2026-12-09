// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Merkle Tree and Merkle Airdrop
 * @notice Adapted from Solidity by Example - merkle-tree, airdrop
 *         (https://solidity-by-example.org/app/merkle-tree/), MIT.
 *
 * PROBLEM
 *   Storing 10,000 eligible addresses on-chain costs a fortune.
 *
 * SOLUTION
 *   Store ONE 32-byte root. Each user proves membership with log2(n) hashes.
 *
 *                 root
 *               /      \
 *           h(01)       h(23)
 *           /  \        /  \
 *         L0    L1    L2    L3      <- leaves = hash(account, amount)
 *
 *   Proof for L2 = [L3, h(01)]. Hash upward and compare with the root.
 *
 * DETAILS THAT MATTER
 *   - Sorted pairs: hash(min(a,b), max(a,b)), so the proof needs no left/right
 *     flags. This matches OpenZeppelin MerkleProof and the merkletreejs `sortPairs` option.
 *   - Double-hash leaves: keccak256(bytes.concat(keccak256(abi.encode(...)))).
 *     A leaf (64 bytes before hashing) can then never be confused with an
 *     inner node, which prevents second-preimage attacks.
 *   - Track claims, or the same proof can be used twice.
 */
library MerkleProof {
    function verify(bytes32[] memory proof, bytes32 root, bytes32 leaf) internal pure returns (bool) {
        return processProof(proof, leaf) == root;
    }

    function processProof(bytes32[] memory proof, bytes32 leaf) internal pure returns (bytes32 computed) {
        computed = leaf;
        for (uint256 i = 0; i < proof.length; i++) {
            computed = hashPair(computed, proof[i]);
        }
    }

    function hashPair(bytes32 a, bytes32 b) internal pure returns (bytes32) {
        return a < b ? keccak256(abi.encodePacked(a, b)) : keccak256(abi.encodePacked(b, a));
    }
}

contract MerkleAirdrop {
    bytes32 public immutable merkleRoot;
    mapping(address => bool) public claimed;

    event Claimed(address indexed account, uint256 amount);

    constructor(bytes32 _merkleRoot) payable {
        merkleRoot = _merkleRoot;
    }

    function leaf(address account, uint256 amount) public pure returns (bytes32) {
        return keccak256(bytes.concat(keccak256(abi.encode(account, amount))));
    }

    function claim(uint256 amount, bytes32[] calldata proof) external {
        require(!claimed[msg.sender], "Already claimed");
        require(MerkleProof.verify(proof, merkleRoot, leaf(msg.sender, amount)), "Invalid proof");

        claimed[msg.sender] = true;
        emit Claimed(msg.sender, amount);

        (bool ok,) = msg.sender.call{value: amount}("");
        require(ok, "Transfer failed");
    }
}
