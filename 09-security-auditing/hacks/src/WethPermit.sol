// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Lesson 16 - Phantom Permit (WETH has no permit)
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/hacks/weth-permit/), MIT.
 *
 * WARNING: ERC20Bank is INTENTIONALLY VULNERABLE. Do not deploy it.
 *
 * BACKGROUND
 *   EIP-2612 `permit()` lets a user approve with a signature instead of a
 *   transaction. WETH (deployed 2017) has NO permit function, but it has a
 *   fallback that does nothing harmful (it calls deposit()). Calling
 *   WETH.permit(...) therefore SUCCEEDS without checking any signature.
 *
 * THE BUG
 *   ERC20Bank assumes "permit did not revert" means "owner signed". It then
 *   pulls `owner`'s tokens and credits an arbitrary `recipient`.
 *
 * THE ATTACK
 *   Many users give a bank an unlimited approval. The attacker calls
 *   depositWithPermit(victim, attacker, amount, ..., v=0, r=0, s=0):
 *     permit() -> WETH fallback, no revert
 *     transferFrom(victim -> bank) works, because of the old approval
 *     the attacker is credited
 *
 * THE FIX (ERC20BankFixed)
 *   - Never let a signature-less path move funds to someone other than the owner.
 *   - Do not assume a token supports permit; a successful call proves nothing.
 *     (Uniswap's Permit2 solves this for any ERC20.)
 */

/// @dev Simplified WETH9: no permit, but a fallback that accepts any call.
contract WETH {
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    fallback() external payable {
        deposit();
    }

    receive() external payable {
        deposit();
    }

    function deposit() public payable {
        balanceOf[msg.sender] += msg.value;
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        if (from != msg.sender && allowance[from][msg.sender] != type(uint256).max) {
            allowance[from][msg.sender] -= amount;
        }
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        return true;
    }
}

interface IERC20Permit {
    function permit(address owner, address spender, uint256 value, uint256 deadline, uint8 v, bytes32 r, bytes32 s)
        external;
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}

contract ERC20Bank {
    IERC20Permit public immutable token;
    mapping(address => uint256) public balanceOf;

    constructor(address _token) {
        token = IERC20Permit(_token);
    }

    function deposit(uint256 amount) external {
        token.transferFrom(msg.sender, address(this), amount);
        balanceOf[msg.sender] += amount;
    }

    function depositWithPermit(
        address owner,
        address recipient,
        uint256 amount,
        uint256 deadline,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external {
        token.permit(owner, address(this), amount, deadline, v, r, s); // BUG: no-op on WETH
        token.transferFrom(owner, address(this), amount);
        balanceOf[recipient] += amount; // BUG: credits whoever the caller chooses
    }
}

contract ERC20BankFixed {
    IERC20Permit public immutable token;
    mapping(address => uint256) public balanceOf;

    constructor(address _token) {
        token = IERC20Permit(_token);
    }

    function deposit(uint256 amount) external {
        token.transferFrom(msg.sender, address(this), amount);
        balanceOf[msg.sender] += amount;
    }

    /// @dev Funds can only ever be credited to the owner who supplied them.
    function depositWithPermit(address owner, uint256 amount, uint256 deadline, uint8 v, bytes32 r, bytes32 s)
        external
    {
        token.permit(owner, address(this), amount, deadline, v, r, s);
        token.transferFrom(owner, address(this), amount);
        balanceOf[owner] += amount;
    }
}
