// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Multi Call and Multi Delegatecall
 * @notice Adapted from Solidity by Example - multi-call, multi-delegatecall
 *         (https://solidity-by-example.org/app/multi-call/), MIT.
 *
 * MULTI CALL (aggregator)
 *   Read many contracts in ONE RPC request. The results also come from the
 *   same block, so they are consistent with each other. (Multicall3 is
 *   deployed at 0xcA11bde05977b3631167028862bE2a173976CA11 on most chains.)
 *
 * MULTI DELEGATECALL (batching)
 *   Let a user run several of YOUR contract's functions in one transaction,
 *   with msg.sender preserved (a normal call would make msg.sender the
 *   aggregator). Uniswap V3's router uses this.
 *
 *   DANGER: inside a delegatecall loop msg.value is re-used on every
 *   iteration. A payable function called 3 times "receives" msg.value 3 times.
 *   Do NOT combine multiDelegatecall with payable functions that credit
 *   msg.value.
 */
contract MultiCall {
    function multiCall(address[] calldata targets, bytes[] calldata data)
        external
        view
        returns (bytes[] memory results)
    {
        require(targets.length == data.length, "length mismatch");
        results = new bytes[](data.length);

        for (uint256 i = 0; i < targets.length; i++) {
            (bool success, bytes memory result) = targets[i].staticcall(data[i]);
            require(success, "call failed");
            results[i] = result;
        }
    }
}

abstract contract MultiDelegatecall {
    error DelegatecallFailed();

    function multiDelegatecall(bytes[] calldata data) external returns (bytes[] memory results) {
        results = new bytes[](data.length);
        for (uint256 i; i < data.length; i++) {
            (bool ok, bytes memory res) = address(this).delegatecall(data[i]);
            if (!ok) revert DelegatecallFailed();
            results[i] = res;
        }
    }
}

/// @dev Example target used by both patterns.
contract Counter is MultiDelegatecall {
    mapping(address => uint256) public countOf;
    event Increment(address indexed caller, uint256 by);

    function inc(uint256 by) external returns (uint256) {
        countOf[msg.sender] += by; // msg.sender preserved through multiDelegatecall
        emit Increment(msg.sender, by);
        return countOf[msg.sender];
    }

    function getCount(address user) external view returns (uint256) {
        return countOf[user];
    }

    function blockNumber() external view returns (uint256) {
        return block.number;
    }
}
