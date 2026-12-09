// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Lesson 15 - Vault Inflation (First-Depositor) Attack
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/hacks/vault-inflation/), MIT.
 *
 * WARNING: InflatableVault is INTENTIONALLY VULNERABLE. Do not deploy it.
 *
 * BACKGROUND - share math used by most vaults (ERC-4626):
 *   shares = assets * totalShares / totalAssets       (rounded DOWN)
 *
 * THE ATTACK
 *   1. Attacker is the first depositor: deposits 1 wei -> 1 share.
 *   2. Attacker DONATES 1e18 tokens straight to the vault (a plain transfer).
 *      totalAssets = 1e18 + 1, totalShares = 1.
 *   3. Victim deposits 1e18:
 *        shares = 1e18 * 1 / (1e18 + 1) = 0     (rounded down!)
 *   4. Attacker redeems 1 share for the whole vault: about 2e18.
 *
 * THE FIX (VaultFixed) - virtual shares and assets (as in OpenZeppelin ERC4626):
 *   shares = assets * (totalShares + 10**OFFSET) / (totalAssets + 1)
 *   The vault acts as if it already held some shares nobody owns, so a
 *   donation goes mostly to those virtual shares and the attacker loses money.
 *   Other options: seed the vault with a first deposit at deployment, or
 *   let depositors pass a `minShares` argument (slippage protection).
 */

interface IERC20 {
    function balanceOf(address) external view returns (uint256);
    function transfer(address, uint256) external returns (bool);
    function transferFrom(address, address, uint256) external returns (bool);
}

contract InflatableVault {
    IERC20 public immutable token;
    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;

    constructor(address _token) {
        token = IERC20(_token);
    }

    function deposit(uint256 amount) external returns (uint256 shares) {
        uint256 totalAssets = token.balanceOf(address(this)); // includes donations
        shares = totalSupply == 0 ? amount : (amount * totalSupply) / totalAssets;

        totalSupply += shares;
        balanceOf[msg.sender] += shares;
        token.transferFrom(msg.sender, address(this), amount);
    }

    function withdraw(uint256 shares) external returns (uint256 amount) {
        amount = (shares * token.balanceOf(address(this))) / totalSupply;

        totalSupply -= shares;
        balanceOf[msg.sender] -= shares;
        token.transfer(msg.sender, amount);
    }
}

contract VaultFixed {
    uint256 public constant DECIMALS_OFFSET = 3; // 10**3 virtual shares

    IERC20 public immutable token;
    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;

    constructor(address _token) {
        token = IERC20(_token);
    }

    function _totalAssets() internal view returns (uint256) {
        return token.balanceOf(address(this));
    }

    function deposit(uint256 amount) external returns (uint256 shares) {
        shares = (amount * (totalSupply + 10 ** DECIMALS_OFFSET)) / (_totalAssets() + 1);
        require(shares > 0, "Zero shares");

        totalSupply += shares;
        balanceOf[msg.sender] += shares;
        token.transferFrom(msg.sender, address(this), amount);
    }

    function withdraw(uint256 shares) external returns (uint256 amount) {
        amount = (shares * (_totalAssets() + 1)) / (totalSupply + 10 ** DECIMALS_OFFSET);

        totalSupply -= shares;
        balanceOf[msg.sender] -= shares;
        token.transfer(msg.sender, amount);
    }
}
