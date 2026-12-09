# Solidity by Example: Course Map

[Solidity by Example](https://solidity-by-example.org/) (SBE) is a free collection of short, focused Solidity
examples. This course uses it as a companion reference. This page lists every SBE topic and where the course
covers it, so you can read the short SBE version first and then the longer course lesson (or the other way round).

**Legend:** **Runnable** means a Foundry project with tests (`forge test`). **Lesson** means explained in a module README or example file.

SBE content is MIT licensed, Copyright (c) 2018 Tasuku Nakamura. The adapted code in
[`09-security-auditing/hacks/`](./09-security-auditing/hacks/) and [`advanced-solidity/examples/`](./advanced-solidity/examples/)
credits the original page in each file header.

---

## Basics

| SBE topic | Where in this course |
| --------- | -------------------- |
| [Hello World](https://solidity-by-example.org/hello-world/), [First App](https://solidity-by-example.org/first-app/) | [Module 1 - examples/01-hello-world.sol](./01-solidity-fundamentals/examples/01-hello-world.sol) |
| [Primitive Data Types](https://solidity-by-example.org/primitives/), [Variables](https://solidity-by-example.org/variables/), [Constants](https://solidity-by-example.org/constants/), [Immutable](https://solidity-by-example.org/immutable/), [Ether and Wei](https://solidity-by-example.org/ether-units/) | [Module 1 - examples/02-data-types.sol](./01-solidity-fundamentals/examples/02-data-types.sol), [complete syntax guide](./01-solidity-fundamentals/02-syntax-mastery/complete-syntax-guide.md) (constants, immutable, units) |
| [Reading and Writing to a State Variable](https://solidity-by-example.org/state-variables/), [Gas](https://solidity-by-example.org/gas/) | [Module 1](./01-solidity-fundamentals/), [Module 3 - gas analysis](./03-advanced-data-structures/gas-analysis/optimization-guide.md) |
| [If / Else](https://solidity-by-example.org/if-else/), [For and While Loop](https://solidity-by-example.org/loop/), [Function](https://solidity-by-example.org/function/), [View and Pure Functions](https://solidity-by-example.org/view-and-pure-functions/) | [Module 1 - examples/03-functions-control-flow.sol](./01-solidity-fundamentals/examples/03-functions-control-flow.sol) |
| [Mapping](https://solidity-by-example.org/mapping/), [Array](https://solidity-by-example.org/array/), [Enum](https://solidity-by-example.org/enum/), [Structs](https://solidity-by-example.org/structs/), [Data Locations](https://solidity-by-example.org/data-locations/) | [Module 3 - Advanced Data Structures](./03-advanced-data-structures/) |
| [User Defined Value Types](https://solidity-by-example.org/user-defined-value-types/) | **Runnable:** [advanced-solidity/examples - UserDefinedValueTypes.sol](./advanced-solidity/examples/src/UserDefinedValueTypes.sol) |
| [Transient Storage](https://solidity-by-example.org/transient-storage/) | **Runnable:** [advanced-solidity/examples - TransientStorage.sol](./advanced-solidity/examples/src/TransientStorage.sol) |
| [Error](https://solidity-by-example.org/error/), [Try Catch](https://solidity-by-example.org/try-catch/) | [Module 4 - examples/01-error-handling.sol](./04-error-handling-security/examples/01-error-handling.sol) |
| [Function Modifier](https://solidity-by-example.org/function-modifier/), [Inheritance](https://solidity-by-example.org/inheritance/), [Shadowing Inherited State Variables](https://solidity-by-example.org/shadowing-inherited-state-variables/), [Calling Parent Contracts](https://solidity-by-example.org/super/), [Visibility](https://solidity-by-example.org/visibility/), [Interface](https://solidity-by-example.org/interface/) | [Module 2 - Contract Structure and OOP](./02-contract-structure-oop/) |
| [Events](https://solidity-by-example.org/events/), [Events Advanced](https://solidity-by-example.org/events-advanced/), [Constructor](https://solidity-by-example.org/constructor/) | [Module 1](./01-solidity-fundamentals/), [Module 2](./02-contract-structure-oop/) |
| [Payable](https://solidity-by-example.org/payable/), [Sending Ether](https://solidity-by-example.org/sending-ether/), [Fallback](https://solidity-by-example.org/fallback/) | [Module 1 - Digital Bank project](./01-solidity-fundamentals/03-real-projects/digital-bank/), [Module 4](./04-error-handling-security/) |
| [Call](https://solidity-by-example.org/call/), [Function Selector](https://solidity-by-example.org/function-selector/), [ABI Encode](https://solidity-by-example.org/abi-encode/), [ABI Decode](https://solidity-by-example.org/abi-decode/) | **Runnable:** [advanced-solidity/examples - AbiAndSelectors.sol](./advanced-solidity/examples/src/AbiAndSelectors.sol) |
| [Delegatecall](https://solidity-by-example.org/delegatecall/) | **Runnable:** [advanced-solidity/examples - Delegatecall.sol](./advanced-solidity/examples/src/Delegatecall.sol) |
| [Calling Other Contract](https://solidity-by-example.org/calling-contract/), [Contract that Creates other Contracts](https://solidity-by-example.org/new-contract/), [Import](https://solidity-by-example.org/import/), [Library](https://solidity-by-example.org/library/) | [Module 2 - Token System project (TokenFactory, TokenRegistry)](./02-contract-structure-oop/projects/01-token-system/) |
| [Hashing with Keccak256](https://solidity-by-example.org/hashing/) | **Runnable:** [AbiAndSelectors.sol](./advanced-solidity/examples/src/AbiAndSelectors.sol) (the `encodePacked` collision) |
| [Verifying Signature](https://solidity-by-example.org/signature/) | **Runnable:** [advanced-solidity/examples - VerifySignature.sol](./advanced-solidity/examples/src/VerifySignature.sol) |
| [Gas Golf](https://solidity-by-example.org/gas-golf/) | **Runnable:** [advanced-solidity/examples - GasGolf.sol](./advanced-solidity/examples/src/GasGolf.sol) |
| [Unchecked Math](https://solidity-by-example.org/unchecked-math/) | **Runnable:** [GasGolf.sol](./advanced-solidity/examples/src/GasGolf.sol), [Hack 02 Arithmetic Overflow](./09-security-auditing/hacks/src/ArithmeticOverflow.sol) |
| [Bitwise Operators](https://solidity-by-example.org/bitwise/) | **Runnable:** [advanced-solidity/examples - Bitwise.sol](./advanced-solidity/examples/src/Bitwise.sol) |
| [Assembly Variable](https://solidity-by-example.org/assembly-variable/), [Conditional](https://solidity-by-example.org/assembly-if/), [Loop](https://solidity-by-example.org/assembly-loop/), [Error](https://solidity-by-example.org/assembly-error/), [Math](https://solidity-by-example.org/assembly-math/) | **Runnable:** [advanced-solidity/examples - AssemblyBasics.sol](./advanced-solidity/examples/src/AssemblyBasics.sol) |

## Applications

| SBE topic | Where in this course |
| --------- | -------------------- |
| [Ether Wallet](https://solidity-by-example.org/app/ether-wallet/) | [Module 1 - Digital Wallet assignment](./01-solidity-fundamentals/assignments/03-digital-wallet.md) |
| [Multi Sig Wallet](https://solidity-by-example.org/app/multi-sig-wallet/) | [Module 4 - SecureVault.sol](./04-error-handling-security/projects/01-secure-vault/SecureVault.sol), **Runnable:** [Hack 13 Signature Replay](./09-security-auditing/hacks/src/SignatureReplay.sol) (signature-based multisig) |
| [Merkle Tree](https://solidity-by-example.org/app/merkle-tree/), [Airdrop](https://solidity-by-example.org/app/airdrop/) | **Runnable:** [advanced-solidity/examples - MerkleAirdrop.sol](./advanced-solidity/examples/src/MerkleAirdrop.sol) |
| [Iterable Mapping](https://solidity-by-example.org/app/iterable-mapping/) | [Module 3 - examples/02-complex-mappings.sol](./03-advanced-data-structures/examples/02-complex-mappings.sol) |
| [ERC20](https://solidity-by-example.org/app/erc20/) | [Module 2 - Token.sol](./02-contract-structure-oop/projects/01-token-system/Token.sol) |
| [ERC721](https://solidity-by-example.org/app/erc721/), [ERC1155](https://solidity-by-example.org/app/erc1155/) | [Module 8 - NFTs and Digital Assets](./08-nft-digital-assets/) |
| [Gasless Token Transfer](https://solidity-by-example.org/app/gasless-token-transfer/) | **Runnable:** [advanced-solidity/examples - GaslessTokenTransfer.sol](./advanced-solidity/examples/src/GaslessTokenTransfer.sol) |
| [Simple Bytecode Contract](https://solidity-by-example.org/app/simple-bytecode-contract/), [Deploy Any Contract](https://solidity-by-example.org/app/deploy-any-contract/) | **Runnable:** [Create2.sol](./advanced-solidity/examples/src/Create2.sol) (`deployBytecode`), [MinimalProxy.sol](./advanced-solidity/examples/src/MinimalProxy.sol) (hand-written bytecode) |
| [Precompute Contract Address with Create2](https://solidity-by-example.org/app/create2/) | **Runnable:** [advanced-solidity/examples - Create2.sol](./advanced-solidity/examples/src/Create2.sol) |
| [Minimal Proxy Contract](https://solidity-by-example.org/app/minimal-proxy/) | **Runnable:** [advanced-solidity/examples - MinimalProxy.sol](./advanced-solidity/examples/src/MinimalProxy.sol) |
| [Upgradeable Proxy](https://solidity-by-example.org/app/upgradeable-proxy/), [Write to Any Slot](https://solidity-by-example.org/app/write-to-any-slot/) | **Runnable:** [UpgradeableProxy.sol](./advanced-solidity/examples/src/UpgradeableProxy.sol), [StorageSlot.sol](./advanced-solidity/examples/src/StorageSlot.sol) |
| [Multi Call](https://solidity-by-example.org/app/multi-call/), [Multi Delegatecall](https://solidity-by-example.org/app/multi-delegatecall/) | **Runnable:** [advanced-solidity/examples - MultiCall.sol](./advanced-solidity/examples/src/MultiCall.sol) |
| [Time Lock](https://solidity-by-example.org/app/time-lock/) | [Module 10 - TreasuryDAO.sol](./10-governance-daos/projects/01-treasury-dao/contracts/TreasuryDAO.sol), [Module 7 - Governance](./07-defi-protocols/projects/04-governance/) |
| [English Auction](https://solidity-by-example.org/app/english-auction/), [Dutch Auction](https://solidity-by-example.org/app/dutch-auction/) | English: [Module 8 - NFTMarketplace.sol](./08-nft-digital-assets/marketplace/NFTMarketplace.sol). Dutch: **gap**, only mentioned in the [Module 8 README](./08-nft-digital-assets/README.md); use SBE as an exercise |
| [Crowd Fund](https://solidity-by-example.org/app/crowd-fund/) | **Gap:** not yet implemented. A good Module 5 exercise: build it with Hardhat and write the test suite |
| [Uni-directional](https://solidity-by-example.org/app/uni-directional-payment-channel/) and [Bi-directional Payment Channels](https://solidity-by-example.org/app/bi-directional-payment-channel/) | [Module 11 - Layer 2 and Cross-Chain](./11-layer2-crosschain/) (state channels) |

## Hacks

All of these are **Runnable** in the [Module 9 Hack Lab](./09-security-auditing/hacks/), each with an exploit test and a fix.

| SBE topic | Lesson |
| --------- | ------ |
| [Re-Entrancy](https://solidity-by-example.org/hacks/re-entrancy/) | [01 Reentrancy.sol](./09-security-auditing/hacks/src/Reentrancy.sol) |
| [Arithmetic Overflow and Underflow](https://solidity-by-example.org/hacks/overflow/) | [02 ArithmeticOverflow.sol](./09-security-auditing/hacks/src/ArithmeticOverflow.sol) |
| [Self Destruct](https://solidity-by-example.org/hacks/self-destruct/) | [03 SelfDestruct.sol](./09-security-auditing/hacks/src/SelfDestruct.sol) |
| [Accessing Private Data](https://solidity-by-example.org/hacks/accessing-private-data/) | [04 AccessingPrivateData.sol](./09-security-auditing/hacks/src/AccessingPrivateData.sol) |
| [Delegatecall](https://solidity-by-example.org/hacks/delegatecall/) | [05 DelegatecallHack.sol](./09-security-auditing/hacks/src/DelegatecallHack.sol) |
| [Source of Randomness](https://solidity-by-example.org/hacks/randomness/) | [06 Randomness.sol](./09-security-auditing/hacks/src/Randomness.sol) |
| [Denial of Service](https://solidity-by-example.org/hacks/denial-of-service/) | [07 DenialOfService.sol](./09-security-auditing/hacks/src/DenialOfService.sol) |
| [Phishing with tx.origin](https://solidity-by-example.org/hacks/phishing-with-tx-origin/) | [08 TxOriginPhishing.sol](./09-security-auditing/hacks/src/TxOriginPhishing.sol) |
| [Hiding Malicious Code with External Contract](https://solidity-by-example.org/hacks/hiding-malicious-code-with-external-contract/) | [09 HidingMaliciousCode.sol](./09-security-auditing/hacks/src/HidingMaliciousCode.sol) |
| [Honeypot](https://solidity-by-example.org/hacks/honeypot/) | [10 Honeypot.sol](./09-security-auditing/hacks/src/Honeypot.sol) |
| [Front Running](https://solidity-by-example.org/hacks/front-running/) | [11 FrontRunning.sol](./09-security-auditing/hacks/src/FrontRunning.sol) |
| [Block Timestamp Manipulation](https://solidity-by-example.org/hacks/block-timestamp-manipulation/) | [12 BlockTimestamp.sol](./09-security-auditing/hacks/src/BlockTimestamp.sol) |
| [Signature Replay](https://solidity-by-example.org/hacks/signature-replay/) | [13 SignatureReplay.sol](./09-security-auditing/hacks/src/SignatureReplay.sol) |
| [Bypass Contract Size Check](https://solidity-by-example.org/hacks/contract-size/) | [14 ContractSize.sol](./09-security-auditing/hacks/src/ContractSize.sol) |
| [Vault Inflation Attack](https://solidity-by-example.org/hacks/vault-inflation/) | [15 VaultInflation.sol](./09-security-auditing/hacks/src/VaultInflation.sol) |
| [WETH Permit](https://solidity-by-example.org/hacks/weth-permit/) | [16 WethPermit.sol](./09-security-auditing/hacks/src/WethPermit.sol) |
| [63 / 64 Gas Rule](https://solidity-by-example.org/hacks/63-64-gas-rule/) | [17 GasRule6364.sol](./09-security-auditing/hacks/src/GasRule6364.sol) |
| [Deploy Different Contracts at the Same Address](https://solidity-by-example.org/hacks/deploy-different-contracts-same-address/) | Read only. Largely obsolete since EIP-6780 (Cancun); see the [Hack Lab notes](./09-security-auditing/hacks/README.md) |

## Testing

| SBE topic | Where in this course |
| --------- | -------------------- |
| [Echidna](https://solidity-by-example.org/tests/echidna/) | [Module 6 - Fuzzing](./06-foundry-development/fuzzing/), [Module 6 - Invariant tests](./06-foundry-development/projects/01-amm-dex/test/Invariant.t.sol) |
| Foundry testing | [Module 6 - Foundry Development](./06-foundry-development/) |

## DeFi

| SBE topic | Where in this course |
| --------- | -------------------- |
| [Constant Product AMM](https://solidity-by-example.org/defi/constant-product-amm/), [Uniswap V2 Swap / Add-Remove Liquidity](https://solidity-by-example.org/defi/uniswap-v2/) | [Module 6 - AMMDEX.sol](./06-foundry-development/projects/01-amm-dex/src/AMMDEX.sol), [Module 7 - UniswapV2Clone.sol](./07-defi-protocols/amm/UniswapV2Clone.sol) |
| [Constant Sum AMM](https://solidity-by-example.org/defi/constant-sum-amm/), [Stable Swap AMM](https://solidity-by-example.org/defi/stable-swap-amm/) | **Gap:** the course implements constant-product only. Read SBE for the constant-sum and Curve stable-swap math |
| [Uniswap V2 / V3 Flash Swap](https://solidity-by-example.org/defi/uniswap-v2-flash-swap/), [Uniswap V3 Flash Loan](https://solidity-by-example.org/defi/uniswap-v3-flash/) | [Module 7 - DeFi Protocols](./07-defi-protocols/) (flash loans) |
| [Vault](https://solidity-by-example.org/defi/vault/) (share math) | **Runnable:** [Hack 15 Vault Inflation](./09-security-auditing/hacks/src/VaultInflation.sol), [Module 7 - Yield Farming](./07-defi-protocols/projects/03-yield-farming/) |
| [Staking Rewards](https://solidity-by-example.org/defi/staking-rewards/), [Discrete Staking Rewards](https://solidity-by-example.org/defi/discrete-staking-rewards/) | [Module 7 - AdvancedYieldFarm.sol](./07-defi-protocols/projects/03-yield-farming/contracts/AdvancedYieldFarm.sol) |
| [Chainlink Price Oracle](https://solidity-by-example.org/defi/chainlink-price-oracle/) | [Module 7 - Lending protocol](./07-defi-protocols/projects/02-lending-protocol/) |
| [Token Lock](https://solidity-by-example.org/defi/token-lock/) | [Hack 02 TimeLock](./09-security-auditing/hacks/src/ArithmeticOverflow.sol) (fixed version) |

## Known Gaps (Contributions Welcome)

These SBE topics have no full implementation in the course yet. Each would make a good contribution
(see [CONTRIBUTING.md](./CONTRIBUTING.md)):

- Crowd Fund (Hardhat project with tests)
- Dutch Auction (Module 8)
- Constant Sum AMM and Stable Swap AMM (Module 7)
- Uni- and bi-directional payment channels as runnable code (Module 11)

## Suggested Way to Use SBE with This Course

1. **Before a module:** skim the matching SBE pages (each takes about 2 minutes) to see the code.
2. **During the module:** work through the course lesson and project for the explanation and real-world context.
3. **After the module:** come back to SBE and rewrite each example from memory. If you can, you've learned it.
