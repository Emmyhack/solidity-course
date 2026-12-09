// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Verifying Signatures
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/signature/), MIT.
 *
 * OFF-CHAIN (e.g. ethers.js / cast)
 *   1. hash = keccak256(abi.encodePacked(to, amount, message, nonce))
 *   2. signature = wallet.signMessage(hash)
 *        -> signs keccak256("\x19Ethereum Signed Message:\n32" ++ hash)  (EIP-191)
 *        -> the prefix makes a signed message different from a signed transaction
 *
 * ON-CHAIN
 *   3. rebuild the same hash and the same prefixed hash
 *   4. ecrecover(prefixedHash, v, r, s) == expected signer ?
 *
 * PITFALLS
 *   - ecrecover returns address(0) for invalid input - always check for it.
 *   - Signature malleability: (r, s, v) and (r, n - s, v') are both valid.
 *     Reject s in the upper half, as OpenZeppelin ECDSA does.
 *   - Replay: include a nonce, address(this) and chainid in what is signed.
 *     See 09-security-auditing/hacks/src/SignatureReplay.sol.
 */
contract VerifySignature {
    // secp256k1n / 2
    uint256 private constant HALF_N = 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF5D576E7357A4501DDFE92F46681B20A0;

    function getMessageHash(address _to, uint256 _amount, string memory _message, uint256 _nonce)
        public
        pure
        returns (bytes32)
    {
        return keccak256(abi.encodePacked(_to, _amount, _message, _nonce));
    }

    function getEthSignedMessageHash(bytes32 _messageHash) public pure returns (bytes32) {
        return keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", _messageHash));
    }

    function verify(
        address _signer,
        address _to,
        uint256 _amount,
        string memory _message,
        uint256 _nonce,
        bytes memory signature
    ) public pure returns (bool) {
        bytes32 ethSignedMessageHash = getEthSignedMessageHash(getMessageHash(_to, _amount, _message, _nonce));
        return recoverSigner(ethSignedMessageHash, signature) == _signer;
    }

    function recoverSigner(bytes32 _ethSignedMessageHash, bytes memory _signature) public pure returns (address) {
        (bytes32 r, bytes32 s, uint8 v) = splitSignature(_signature);
        require(uint256(s) <= HALF_N, "Malleable signature");
        address signer = ecrecover(_ethSignedMessageHash, v, r, s);
        require(signer != address(0), "Invalid signature");
        return signer;
    }

    /// @dev signature = r (32 bytes) ++ s (32 bytes) ++ v (1 byte)
    function splitSignature(bytes memory sig) public pure returns (bytes32 r, bytes32 s, uint8 v) {
        require(sig.length == 65, "Invalid signature length");
        assembly {
            // first 32 bytes of `sig` hold its length - skip them
            r := mload(add(sig, 32))
            s := mload(add(sig, 64))
            v := byte(0, mload(add(sig, 96)))
        }
    }
}
