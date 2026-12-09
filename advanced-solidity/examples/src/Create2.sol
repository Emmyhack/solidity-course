// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title CREATE2 - Precompute Contract Addresses
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/app/create2/), MIT.
 *
 * CREATE   address = keccak256(rlp(deployer, deployerNonce))[12:]
 *          -> depends on the deployer's nonce, so it is hard to predict.
 *
 * CREATE2  address = keccak256(0xff ++ deployer ++ salt ++ keccak256(initCode))[12:]
 *          -> depends only on things you choose, so you know the address
 *             BEFORE deploying it.
 *
 * initCode = creation bytecode ++ abi-encoded constructor arguments
 *
 * USES
 *   Counterfactual wallets (ERC-4337 accounts get an address before deploy),
 *   Uniswap pair addresses computed without a storage lookup, and the same
 *   address on every chain.
 */
contract Wallet {
    address public owner;
    uint256 public foo;

    constructor(address _owner, uint256 _foo) payable {
        owner = _owner;
        foo = _foo;
    }
}

contract Create2Factory {
    event Deployed(address addr, bytes32 salt);

    /// @notice Modern syntax: `new C{salt: s}(args)`.
    function deploy(bytes32 _salt, address _owner, uint256 _foo) public payable returns (address) {
        Wallet w = new Wallet{salt: _salt, value: msg.value}(_owner, _foo);
        emit Deployed(address(w), _salt);
        return address(w);
    }

    /// @notice Low-level version with assembly - deploys ANY init code.
    function deployBytecode(bytes memory bytecode, bytes32 _salt) public payable returns (address addr) {
        assembly {
            // create2(value, offset, size, salt)
            // bytecode in memory: first 32 bytes = length, then the code
            addr := create2(callvalue(), add(bytecode, 0x20), mload(bytecode), _salt)
        }
        require(addr != address(0), "CREATE2 failed");
        emit Deployed(addr, _salt);
    }

    function getBytecode(address _owner, uint256 _foo) public pure returns (bytes memory) {
        return abi.encodePacked(type(Wallet).creationCode, abi.encode(_owner, _foo));
    }

    function getAddress(bytes memory bytecode, bytes32 _salt) public view returns (address) {
        bytes32 hash = keccak256(abi.encodePacked(bytes1(0xff), address(this), _salt, keccak256(bytecode)));
        return address(uint160(uint256(hash)));
    }
}
