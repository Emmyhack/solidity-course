# Advanced Solidity: Runnable Examples

Short, focused contracts for the low-level features and design patterns used in production
protocols. Every example has Foundry tests that show it working.

These examples are adapted from [Solidity by Example](https://solidity-by-example.org/)
(MIT License, Copyright (c) 2018 Tasuku Nakamura) and updated to Solidity 0.8.28.
They add longer explanations, production notes and tests.

## Setup

```bash
cd advanced-solidity/examples
forge install foundry-rs/forge-std --no-git   # first time only
forge test
forge test --mc LowLevelTest -vv              # also prints the gas comparisons
```

## Examples

### Low-level features

| Topic | Source | What you learn | SBE page |
| ----- | ------ | -------------- | -------- |
| Transient storage (EIP-1153) | [TransientStorage.sol](src/TransientStorage.sol) | `transient` keyword, `tstore` and `tload`, cheaper re-entrancy locks, pitfalls | [link](https://solidity-by-example.org/transient-storage/) |
| Delegatecall | [Delegatecall.sol](src/Delegatecall.sol) | `call` vs `delegatecall`: whose storage, `msg.sender` and `msg.value` | [link](https://solidity-by-example.org/delegatecall/) |
| Function selectors and ABI | [AbiAndSelectors.sol](src/AbiAndSelectors.sol) | Selectors, `encodeWithSignature` / `encodeWithSelector` / `encodeCall`, `abi.decode`, `encodePacked` collisions | [link](https://solidity-by-example.org/abi-encode/) |
| Inline assembly | [AssemblyBasics.sol](src/AssemblyBasics.sol) | Yul variables, `if` / `switch`, loops, manual overflow checks, custom errors in assembly | [link](https://solidity-by-example.org/assembly-variable/) |
| User defined value types | [UserDefinedValueTypes.sol](src/UserDefinedValueTypes.sol) | `type X is uint128`, operators with `using {f as +} ... global`, bit packing | [link](https://solidity-by-example.org/user-defined-value-types/) |
| Bitwise operators and bitmaps | [Bitwise.sol](src/Bitwise.sol) | `& \| ^ ~ << >>`, most significant bit, 256 booleans per slot | [link](https://solidity-by-example.org/bitwise/) |
| Gas golf | [GasGolf.sol](src/GasGolf.sol) | `calldata`, caching, short-circuiting, `unchecked` loop counters (measured) | [link](https://solidity-by-example.org/gas-golf/) |

### Contract patterns

| Topic | Source | What you learn | SBE page |
| ----- | ------ | -------------- | -------- |
| CREATE2 | [Create2.sol](src/Create2.sol) | Predict an address before deployment, `new C{salt: s}()` and assembly `create2` | [link](https://solidity-by-example.org/app/create2/) |
| Minimal proxy (EIP-1167) | [MinimalProxy.sol](src/MinimalProxy.sol) | 45-byte clones, `initialize()` instead of constructors | [link](https://solidity-by-example.org/app/minimal-proxy/) |
| Write to any slot | [StorageSlot.sol](src/StorageSlot.sol) | Storage pointers in assembly, EIP-1967 slot derivation | [link](https://solidity-by-example.org/app/write-to-any-slot/) |
| Upgradeable proxy | [UpgradeableProxy.sol](src/UpgradeableProxy.sol) | Transparent proxy, EIP-1967, assembly `fallback`, upgrade rules | [link](https://solidity-by-example.org/app/upgradeable-proxy/) |
| Multi call and multi delegatecall | [MultiCall.sol](src/MultiCall.sol) | Batching reads; batching writes with `msg.sender` preserved; the `msg.value` trap | [link](https://solidity-by-example.org/app/multi-call/) |

### Cryptography

| Topic | Source | What you learn | SBE page |
| ----- | ------ | -------------- | -------- |
| Verifying signatures | [VerifySignature.sol](src/VerifySignature.sol) | EIP-191 prefix, splitting `r, s, v`, `ecrecover`, rejecting malleable signatures | [link](https://solidity-by-example.org/signature/) |
| Merkle tree airdrop | [MerkleAirdrop.sol](src/MerkleAirdrop.sol) | Proofs with sorted pairs, double-hashed leaves, claim tracking | [link](https://solidity-by-example.org/app/merkle-tree/) |
| Gasless token transfer | [GaslessTokenTransfer.sol](src/GaslessTokenTransfer.sol) | EIP-712 domain separator, EIP-2612 `permit`, relayer fees | [link](https://solidity-by-example.org/app/gasless-token-transfer/) |

Tests: [LowLevel.t.sol](test/LowLevel.t.sol), [Patterns.t.sol](test/Patterns.t.sol), [Crypto.t.sol](test/Crypto.t.sol).

## Related Attacks

Most of these features have a matching attack in the [Module 9 Hack Lab](../../09-security-auditing/hacks/):

| Feature | Attack lesson |
| ------- | ------------- |
| Delegatecall, proxies | 05 Unsafe delegatecall |
| Storage slots | 04 Accessing private data |
| Signatures | 13 Signature replay |
| Permit | 16 Phantom permit (WETH) |
| Transient storage lock | 01 Re-entrancy |

## Exercises

1. Turn `CloneFactory.clone` into `cloneDeterministic(impl, salt)` with `create2`, and add `predictAddress`.
2. Convert `UpgradeableProxy` to the UUPS pattern, with `upgradeTo` in the logic contract. What happens if V2 forgets to include it?
3. Add `CounterV3`, which adds a new state variable **before** `count`. Write a test that shows the storage corruption.
4. Write a Merkle tree builder in a Foundry script for 8 addresses and produce proofs for all of them.
5. Use `forge snapshot` to measure each Gas Golf step separately and write the results in a table.
