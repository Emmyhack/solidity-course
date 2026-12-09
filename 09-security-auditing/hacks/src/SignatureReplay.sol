// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Lesson 13 - Signature Replay
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/hacks/signature-replay/), MIT.
 *
 * WARNING: MultiSigWallet is INTENTIONALLY VULNERABLE. Do not deploy it.
 *
 * THE BUG
 *   Owners sign "send `amount` to `to`". The wallet checks the signatures,
 *   but nothing stops the SAME signatures from being used again:
 *     - again on this wallet (same message)
 *     - on another wallet with the same owners (no contract address)
 *     - on another chain (no chain id)
 *
 * THE FIX (MultiSigWalletFixed)
 *   Sign over (address(this), block.chainid, to, amount, nonce) and mark
 *   each tx hash as executed. In production, use EIP-712 typed data
 *   (see advanced-solidity/examples/src/GaslessTokenTransfer.sol) and
 *   OpenZeppelin's ECDSA, which also rejects malleable signatures.
 */

library SigUtils {
    function toEthSignedMessageHash(bytes32 hash) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", hash));
    }

    function recover(bytes32 ethSignedHash, bytes memory sig) internal pure returns (address) {
        require(sig.length == 65, "Invalid signature length");
        bytes32 r;
        bytes32 s;
        uint8 v;
        assembly {
            r := mload(add(sig, 32))
            s := mload(add(sig, 64))
            v := byte(0, mload(add(sig, 96)))
        }
        address signer = ecrecover(ethSignedHash, v, r, s);
        require(signer != address(0), "Invalid signature");
        return signer;
    }
}

contract MultiSigWallet {
    address[2] public owners;

    constructor(address[2] memory _owners) payable {
        owners = _owners;
    }

    function deposit() external payable {}

    function transfer(address _to, uint256 _amount, bytes[2] memory _sigs) external {
        bytes32 txHash = getTxHash(_to, _amount);
        require(_checkSigs(_sigs, txHash), "Invalid sig");

        (bool sent,) = _to.call{value: _amount}("");
        require(sent, "Failed to send Ether");
    }

    // BUG: no nonce, no contract address, no chain id
    function getTxHash(address _to, uint256 _amount) public pure returns (bytes32) {
        return keccak256(abi.encodePacked(_to, _amount));
    }

    function _checkSigs(bytes[2] memory _sigs, bytes32 _txHash) private view returns (bool) {
        bytes32 ethSignedHash = SigUtils.toEthSignedMessageHash(_txHash);
        for (uint256 i = 0; i < _sigs.length; i++) {
            if (SigUtils.recover(ethSignedHash, _sigs[i]) != owners[i]) {
                return false;
            }
        }
        return true;
    }
}

contract MultiSigWalletFixed {
    address[2] public owners;
    mapping(bytes32 => bool) public executed;

    constructor(address[2] memory _owners) payable {
        owners = _owners;
    }

    function deposit() external payable {}

    function transfer(address _to, uint256 _amount, uint256 _nonce, bytes[2] memory _sigs) external {
        bytes32 txHash = getTxHash(_to, _amount, _nonce);
        require(!executed[txHash], "Tx already executed");
        require(_checkSigs(_sigs, txHash), "Invalid sig");

        executed[txHash] = true;

        (bool sent,) = _to.call{value: _amount}("");
        require(sent, "Failed to send Ether");
    }

    function getTxHash(address _to, uint256 _amount, uint256 _nonce) public view returns (bytes32) {
        return keccak256(abi.encodePacked(address(this), block.chainid, _to, _amount, _nonce));
    }

    function _checkSigs(bytes[2] memory _sigs, bytes32 _txHash) private view returns (bool) {
        bytes32 ethSignedHash = SigUtils.toEthSignedMessageHash(_txHash);
        for (uint256 i = 0; i < _sigs.length; i++) {
            if (SigUtils.recover(ethSignedHash, _sigs[i]) != owners[i]) {
                return false;
            }
        }
        return true;
    }
}
