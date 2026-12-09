// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Delegatecall
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/delegatecall/), MIT.
 *
 *   call          -> runs B's code in B's context    (B's storage, msg.sender = A)
 *   delegatecall  -> runs B's code in A's context    (A's storage, msg.sender = original caller)
 *
 * The storage layout of A MUST match B: B's code writes slot numbers,
 * not variable names. A mismatch overwrites the wrong data.
 * See 09-security-auditing/hacks/src/DelegatecallHack.sol for the attacks.
 *
 * This is the building block of proxies (UpgradeableProxy.sol), minimal clones
 * (MinimalProxy.sol) and multi-delegatecall batching (MultiCall.sol).
 */

/// @dev Logic contract. Its storage is never used when called via delegatecall.
contract Logic {
    uint256 public num; // slot 0
    address public sender; // slot 1
    uint256 public value; // slot 2

    function setVars(uint256 _num) public payable {
        num = _num;
        sender = msg.sender;
        value = msg.value;
    }
}

/// @dev Caller with the SAME layout. State changes land here.
contract Caller {
    uint256 public num;
    address public sender;
    uint256 public value;

    event DelegateResponse(bool success, bytes data);
    event CallResponse(bool success, bytes data);

    function setVarsDelegateCall(address _logic, uint256 _num) external payable {
        (bool success, bytes memory data) =
            _logic.delegatecall(abi.encodeWithSelector(Logic.setVars.selector, _num));
        require(success, "delegatecall failed");
        emit DelegateResponse(success, data);
    }

    function setVarsCall(address _logic, uint256 _num) external payable {
        (bool success, bytes memory data) =
            _logic.call{value: msg.value}(abi.encodeWithSelector(Logic.setVars.selector, _num));
        require(success, "call failed");
        emit CallResponse(success, data);
    }
}
