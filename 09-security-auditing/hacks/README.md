# Module 9 Lab: Hack It, Then Fix It

Seventeen real smart contract attack patterns. Each lesson has three parts:

1. **A vulnerable contract.** It looks reasonable at first glance.
2. **An attack contract or test.** Foundry runs the exploit, so you can see it work.
3. **A fixed version.** It stops the attack, and a test proves that.

The lessons are adapted from the **Hacks** section of
[Solidity by Example](https://solidity-by-example.org/) (MIT License, Copyright (c) 2018 Tasuku Nakamura).
They have been updated to Solidity 0.8.28, given longer explanations, and paired with Foundry tests.

> **WARNING:** Contracts without "Fixed" or "Safe" in their names are intentionally vulnerable.
> Never deploy them to a network with real value.

## Setup

```bash
cd 09-security-auditing/hacks
forge install foundry-rs/forge-std --no-git   # first time only
forge build
forge test                                    # all lessons
forge test --mc ReentrancyTest -vvvv          # one lesson, with a full call trace
```

Requires [Foundry](https://book.getfoundry.sh/getting-started/installation). The project targets `solc 0.8.28` and `evm_version = cancun`, because the fixes use transient storage.

## Lessons

| #   | Lesson | Source | Test | What goes wrong | The fix |
| --- | ------ | ------ | ---- | --------------- | ------- |
| 01 | Re-entrancy | [Reentrancy.sol](src/Reentrancy.sol) | [Reentrancy.t.sol](test/Reentrancy.t.sol) | Sends Ether before updating the balance; the receiver re-enters `withdraw()` | Checks-Effects-Interactions plus a `transient` lock |
| 02 | Arithmetic overflow | [ArithmeticOverflow.sol](src/ArithmeticOverflow.sol) | [ArithmeticOverflow.t.sol](test/ArithmeticOverflow.t.sol) | User input added inside `unchecked {}` wraps to 0 | Keep checked math for anything user-controlled |
| 03 | Forced Ether (`selfdestruct`) | [SelfDestruct.sol](src/SelfDestruct.sol) | [SelfDestruct.t.sol](test/SelfDestruct.t.sol) | Game logic reads `address(this).balance` | Track deposits in a state variable |
| 04 | Accessing private data | [AccessingPrivateData.sol](src/AccessingPrivateData.sol) | [AccessingPrivateData.t.sol](test/AccessingPrivateData.t.sol) | `private` data is readable from storage slots | Never store secrets on-chain |
| 05 | Unsafe delegatecall | [DelegatecallHack.sol](src/DelegatecallHack.sol) | [DelegatecallHack.t.sol](test/DelegatecallHack.t.sol) | Forwarded calldata or mismatched storage layout overwrites `owner` | Stateless libraries, identical layouts, no user-controlled delegatecall |
| 06 | Insecure randomness | [Randomness.sol](src/Randomness.sol) | [MiscHacks.t.sol](test/MiscHacks.t.sol) | `blockhash` and `timestamp` are known within the same block | Chainlink VRF or commit-reveal |
| 07 | Denial of service | [DenialOfService.sol](src/DenialOfService.sol) | [MiscHacks.t.sol](test/MiscHacks.t.sol) | A contract that rejects Ether blocks every later refund | Pull payments instead of push |
| 08 | `tx.origin` phishing | [TxOriginPhishing.sol](src/TxOriginPhishing.sol) | [MiscHacks.t.sol](test/MiscHacks.t.sol) | Owner calls the attacker's contract, which calls the wallet | Authorise with `msg.sender` |
| 09 | Hidden malicious code | [HidingMaliciousCode.sol](src/HidingMaliciousCode.sol) | [MiscHacks.t.sol](test/MiscHacks.t.sol) | `Bar(addr)` is only a cast, so `addr` can be any contract | Create dependencies with `new`, or verify the code at public addresses |
| 10 | Honeypot | [Honeypot.sol](src/Honeypot.sol) | [MiscHacks.t.sol](test/MiscHacks.t.sol) | Bait: looks re-entrant, but the hidden logger reverts every withdrawal | Read every contract you interact with |
| 11 | Front running | [FrontRunning.sol](src/FrontRunning.sol) | [FrontRunning.t.sol](test/FrontRunning.t.sol) | The answer is visible in the mempool and gets copied | Commit-reveal bound to `msg.sender` |
| 12 | Block timestamp | [BlockTimestamp.sol](src/BlockTimestamp.sol) | [MiscHacks.t.sol](test/MiscHacks.t.sol) | Payout depends on `block.timestamp % 15` | Use time only for coarse deadlines |
| 13 | Signature replay | [SignatureReplay.sol](src/SignatureReplay.sol) | [SignatureReplay.t.sol](test/SignatureReplay.t.sol) | One approval is replayed many times and on other wallets | Sign nonce, `address(this)` and `chainid`; track executed hashes |
| 14 | Contract size check | [ContractSize.sol](src/ContractSize.sol) | [MiscHacks.t.sol](test/MiscHacks.t.sol) | `code.length == 0` during a constructor | Don't rely on "is this a contract?" checks |
| 15 | Vault inflation | [VaultInflation.sol](src/VaultInflation.sol) | [VaultInflation.t.sol](test/VaultInflation.t.sol) | A first-depositor donation rounds the victim's shares to 0 | Virtual shares and assets (as in OpenZeppelin ERC-4626) |
| 16 | Phantom permit (WETH) | [WethPermit.sol](src/WethPermit.sol) | [WethPermit.t.sol](test/WethPermit.t.sol) | `permit()` hits WETH's fallback and "succeeds" without a signature | Only credit the owner; don't assume permit exists |
| 17 | 63/64 gas rule | [GasRule6364.sol](src/GasRule6364.sol) | [GasRule6364.t.sol](test/GasRule6364.t.sol) | Gas refund overpays by 1/64 of the caller-chosen gas | Subtract `gasleft() / 63` |

Not included: SBE's "Deploy Different Contracts at the Same Address" relies on `selfdestruct`
clearing code. Since the Cancun upgrade ([EIP-6780](https://eips.ethereum.org/EIPS/eip-6780)), that only works when the contract is
created and destroyed in the same transaction, so the classic version of the attack is largely obsolete.
Read the [original write-up](https://solidity-by-example.org/hacks/deploy-different-contracts-same-address/) for the history.

## How to Study Each Lesson

1. Read the header comment in the source file. It explains the bug, the attack and the fix.
2. **Before** running the test, try to write the exploit yourself.
3. Run the test with `-vvvv` and follow the call trace. Re-entrancy is especially clear this way.
4. Change the fixed contract back to the vulnerable form and watch the "fixed" test fail.
5. Use the [security checklist](../../04-error-handling-security/tools/security-checklist.md) to search the module's other projects for the same bug class.

## Exercises

1. **Cross-function re-entrancy:** add a `transfer()` to `EtherStoreFixed` that does not use the lock. Can an attacker re-enter `transfer()` from inside `withdraw()`? Write the test.
2. **Read-only re-entrancy:** write a contract whose `view` function returns a stale price during a re-entrant call.
3. **ERC-4626 inflation, part 2:** replace the virtual-shares fix with a "dead shares" fix (mint 1000 shares to `address(0)` on the first deposit) and compare.
4. **EIP-712:** upgrade `MultiSigWalletFixed` to sign EIP-712 typed data. See [GaslessTokenTransfer.sol](../../advanced-solidity/examples/src/GaslessTokenTransfer.sol).
