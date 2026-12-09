// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Function Selectors, ABI Encode and ABI Decode
 * @notice Adapted from Solidity by Example - function-selector, abi-encode, abi-decode,
 *         call (https://solidity-by-example.org/), MIT.
 *
 * FUNCTION SELECTOR
 *   The first 4 bytes of calldata tell the contract which function to run:
 *     bytes4(keccak256("transfer(address,uint256)")) == 0xa9059cbb
 *   No spaces, no parameter names, canonical types (uint256 not uint).
 *
 * FOUR WAYS TO BUILD CALLDATA - all produce identical bytes:
 *   abi.encodeWithSignature("transfer(address,uint256)", to, amt)  typo-prone string
 *   abi.encodeWithSelector(IERC20.transfer.selector, to, amt)      no type check on args
 *   abi.encodeCall(IERC20.transfer, (to, amt))                     TYPE-CHECKED - preferred
 *   abi.encodePacked(...)                                          NOT valid calldata; for hashing
 *
 * abi.encodePacked WARNING
 *   Packed encoding of two dynamic types can collide:
 *     encodePacked("AAA", "BBB") == encodePacked("AA", "ABBB")
 *   Use abi.encode (or bytes.concat with fixed sizes) when hashing user input.
 */
interface IERC20 {
    function transfer(address, uint256) external returns (bool);
}

contract FunctionSelector {
    function getSelector(string calldata _func) external pure returns (bytes4) {
        return bytes4(keccak256(bytes(_func)));
    }
}

contract AbiEncode {
    function encodeWithSignature(address to, uint256 amount) external pure returns (bytes memory) {
        return abi.encodeWithSignature("transfer(address,uint256)", to, amount);
    }

    function encodeWithSelector(address to, uint256 amount) external pure returns (bytes memory) {
        return abi.encodeWithSelector(IERC20.transfer.selector, to, amount);
    }

    function encodeCall(address to, uint256 amount) external pure returns (bytes memory) {
        // Compile error if the arguments do not match transfer(address,uint256)
        return abi.encodeCall(IERC20.transfer, (to, amount));
    }

    /// @dev Shows the encodePacked collision.
    function packedCollision() external pure returns (bool) {
        return keccak256(abi.encodePacked("AAA", "BBB")) == keccak256(abi.encodePacked("AA", "ABBB"));
    }

    function encodeNoCollision() external pure returns (bool) {
        return keccak256(abi.encode("AAA", "BBB")) == keccak256(abi.encode("AA", "ABBB"));
    }
}

contract AbiDecode {
    struct MyStruct {
        string name;
        uint256[2] nums;
    }

    function encode(uint256 x, address addr, uint256[] calldata arr, MyStruct calldata myStruct)
        external
        pure
        returns (bytes memory)
    {
        return abi.encode(x, addr, arr, myStruct);
    }

    function decode(bytes calldata data)
        external
        pure
        returns (uint256 x, address addr, uint256[] memory arr, MyStruct memory myStruct)
    {
        (x, addr, arr, myStruct) = abi.decode(data, (uint256, address, uint256[], MyStruct));
    }
}

/// @dev Low-level `call` to a function, plus decoding its return value.
contract LowLevelCall {
    event Response(bool success, bytes data);

    function callTransfer(address token, address to, uint256 amount) external returns (bool ok) {
        (bool success, bytes memory data) = token.call(abi.encodeCall(IERC20.transfer, (to, amount)));
        emit Response(success, data);
        // Some tokens (e.g. USDT) return nothing - treat empty return data as success
        ok = success && (data.length == 0 || abi.decode(data, (bool)));
    }
}
