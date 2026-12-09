// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title Gasless Token Transfer (EIP-2612 permit + EIP-712)
 * @notice Adapted from Solidity by Example (https://solidity-by-example.org/app/gasless-token-transfer/), MIT.
 *
 * PROBLEM
 *   A user holds tokens but no ETH for gas.
 *
 * FLOW
 *   1. Sender signs a typed EIP-712 "Permit" message OFF-CHAIN (free):
 *        Permit(owner, spender = GaslessTokenTransfer, value = amount + fee, nonce, deadline)
 *   2. A relayer submits GaslessTokenTransfer.send(...) and pays the gas.
 *   3. The contract calls token.permit(...) -> approval set from the signature,
 *      then moves `amount` to the receiver and `fee` to the relayer.
 *
 * EIP-712 IN ONE PICTURE
 *   digest = keccak256("\x19\x01" ++ DOMAIN_SEPARATOR ++ keccak256(typed struct))
 *   DOMAIN_SEPARATOR binds the signature to: token name, version, chainId,
 *   and token address, which stops cross-chain and cross-contract replay. The
 *   nonce stops same-contract replay.
 *
 * Production code: OpenZeppelin ERC20Permit, or Uniswap Permit2 for tokens
 * without permit. See also 09-security-auditing/hacks/src/WethPermit.sol.
 */
contract ERC20Permit {
    string public name;
    string public symbol;
    uint8 public constant decimals = 18;
    uint256 public totalSupply;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;
    mapping(address => uint256) public nonces;

    bytes32 public constant PERMIT_TYPEHASH =
        keccak256("Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)");

    uint256 private immutable INITIAL_CHAIN_ID;
    bytes32 private immutable INITIAL_DOMAIN_SEPARATOR;

    constructor(string memory _name, string memory _symbol) {
        name = _name;
        symbol = _symbol;
        INITIAL_CHAIN_ID = block.chainid;
        INITIAL_DOMAIN_SEPARATOR = _computeDomainSeparator();
    }

    function DOMAIN_SEPARATOR() public view returns (bytes32) {
        // Recompute after a chain fork so old signatures do not work on the new chain
        return block.chainid == INITIAL_CHAIN_ID ? INITIAL_DOMAIN_SEPARATOR : _computeDomainSeparator();
    }

    function _computeDomainSeparator() internal view returns (bytes32) {
        return keccak256(
            abi.encode(
                keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"),
                keccak256(bytes(name)),
                keccak256("1"),
                block.chainid,
                address(this)
            )
        );
    }

    function permit(address owner, address spender, uint256 value, uint256 deadline, uint8 v, bytes32 r, bytes32 s)
        external
    {
        require(deadline >= block.timestamp, "PERMIT_DEADLINE_EXPIRED");

        bytes32 structHash = keccak256(abi.encode(PERMIT_TYPEHASH, owner, spender, value, nonces[owner]++, deadline));
        bytes32 digest = keccak256(abi.encodePacked("\x19\x01", DOMAIN_SEPARATOR(), structHash));

        address recovered = ecrecover(digest, v, r, s);
        require(recovered != address(0) && recovered == owner, "INVALID_SIGNER");

        allowance[owner][spender] = value;
    }

    function mint(address to, uint256 amount) external {
        totalSupply += amount;
        balanceOf[to] += amount;
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        return true;
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        allowance[from][msg.sender] -= amount;
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        return true;
    }
}

contract GaslessTokenTransfer {
    function send(
        address token,
        address sender,
        address receiver,
        uint256 amount,
        uint256 fee,
        uint256 deadline,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external {
        ERC20Permit(token).permit(sender, address(this), amount + fee, deadline, v, r, s);
        require(ERC20Permit(token).transferFrom(sender, receiver, amount), "transfer failed");
        require(ERC20Permit(token).transferFrom(sender, msg.sender, fee), "fee failed"); // relayer gets fee
    }
}
