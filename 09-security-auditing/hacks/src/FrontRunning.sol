// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Lesson 11 - Front Running
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/hacks/front-running/), MIT.
 *
 * WARNING: FindThisHash is INTENTIONALLY VULNERABLE. Do not deploy it.
 *
 * THE BUG
 *   Transactions wait in a public mempool before they are mined. Anyone can
 *   read Alice's pending solve("Ethereum") and send the same call with a
 *   higher gas price (priority fee), so their copy is mined first.
 *
 * THE FIX (FindThisHashCommitReveal)
 *   Commit-reveal:
 *     1. commit:  submit keccak256(msg.sender, solution, secret). It reveals
 *                 nothing and includes the sender's address.
 *     2. reveal:  in a LATER block, reveal solution + secret.
 *   If Eve copies Alice's commit, the hash includes ALICE's address, so Eve
 *   cannot reveal it. If Eve copies Alice's reveal, Eve has no commit.
 */
contract FindThisHash {
    bytes32 public constant HASH = keccak256(abi.encodePacked("Ethereum"));

    constructor() payable {}

    function solve(string memory solution) public {
        require(HASH == keccak256(abi.encodePacked(solution)), "Incorrect answer");

        (bool sent,) = msg.sender.call{value: 10 ether}("");
        require(sent, "Failed to send Ether");
    }
}

contract FindThisHashCommitReveal {
    struct Commit {
        bytes32 solutionHash;
        uint64 commitBlock;
        bool revealed;
    }

    bytes32 public constant HASH = keccak256(abi.encodePacked("Ethereum"));

    address public winner;
    bool public ended;
    mapping(address => Commit) public commits;

    constructor() payable {}

    /// @dev Helper - in practice compute this off-chain so the solution is never sent in plain text.
    function getHash(address sender, string calldata solution, bytes32 secret) public pure returns (bytes32) {
        return keccak256(abi.encodePacked(sender, solution, secret));
    }

    function commitSolution(bytes32 _solutionHash) public {
        require(!ended, "Already ended");
        require(commits[msg.sender].commitBlock == 0, "Already committed");
        commits[msg.sender] = Commit(_solutionHash, uint64(block.number), false);
    }

    function revealSolution(string calldata _solution, bytes32 _secret) public {
        require(!ended, "Already ended");

        Commit storage c = commits[msg.sender];
        require(c.commitBlock != 0, "Not committed");
        require(c.commitBlock < block.number, "Reveal in a later block");
        require(!c.revealed, "Already revealed");
        require(getHash(msg.sender, _solution, _secret) == c.solutionHash, "Hash mismatch");
        require(HASH == keccak256(abi.encodePacked(_solution)), "Incorrect answer");

        c.revealed = true;
        ended = true;
        winner = msg.sender;

        (bool sent,) = msg.sender.call{value: 10 ether}("");
        require(sent, "Failed to send Ether");
    }
}
