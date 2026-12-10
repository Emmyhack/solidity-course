// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "@openzeppelin/contracts/token/ERC721/IERC721Receiver.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/IERC721Metadata.sol";
import "@openzeppelin/contracts/utils/introspection/ERC165.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/Strings.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/**
 * @title OptimizedERC721
 * @dev Gas-optimized ERC721 implementation with batch minting capabilities
 * 
 * Key optimizations:
 * - Packed token data in single storage slot
 * - Batch minting reduces per-token gas cost
 * - Efficient ownership lookup with minimal storage reads
 * - Owner enumeration for dApps without full indexing
 *
 * Design note: this is a standalone ERC-721. It implements the IERC721 interfaces
 * directly instead of inheriting OpenZeppelin's ERC721, because it keeps ownership,
 * balances and approvals in its own (packed) storage. Inheriting ERC721 as well would
 * leave two copies of that state, and OpenZeppelin's functions would read the wrong one.
 */
contract OptimizedERC721 is ERC165, IERC721, IERC721Metadata, Ownable, ReentrancyGuard {
    using Strings for uint256;

    // =============================================================
    //                            STORAGE
    // =============================================================

    /**
     * @dev Packed token data for gas efficiency
     * - owner: Token owner address (160 bits)
     * - timestamp: Mint timestamp (96 bits) - fits until year 2515
     * Total: 256 bits (single storage slot)
     */
    struct TokenData {
        address owner;
        uint96 timestamp;
    }

    // Token ID → Packed token data
    mapping(uint256 => TokenData) private _packedTokenData;
    
    // Owner → Balance mapping
    mapping(address => uint256) private _balances;
    
    // Token ID → Approved address mapping
    mapping(uint256 => address) private _tokenApprovals;
    
    // Owner → Operator → Approved mapping
    mapping(address => mapping(address => bool)) private _operatorApprovals;

    // Owner → Owned tokens array (for enumeration)
    mapping(address => uint256[]) private _ownedTokens;
    
    // Token ID → Index in owner's token array
    mapping(uint256 => uint256) private _ownedTokensIndex;

    // Collection name and symbol
    string private _name;
    string private _symbol;

    // Current token ID counter
    uint256 private _currentIndex = 1;
    
    // Base URI for token metadata
    string private _baseTokenURI;
    
    // Collection settings
    uint256 public maxSupply;
    uint256 public mintPrice;
    uint256 public maxBatchSize = 20;
    bool public mintingEnabled = true;

    // =============================================================
    //                            EVENTS
    // =============================================================

    event BatchMint(address indexed to, uint256 indexed startTokenId, uint256 quantity);
    event MintPriceUpdated(uint256 newPrice);
    event BaseURIUpdated(string newBaseURI);

    // =============================================================
    //                         CONSTRUCTOR
    // =============================================================

    constructor(
        string memory name,
        string memory symbol,
        string memory baseURI,
        uint256 _maxSupply,
        uint256 _mintPrice
    ) {
        _name = name;
        _symbol = symbol;
        _baseTokenURI = baseURI;
        maxSupply = _maxSupply;
        mintPrice = _mintPrice;
    }

    // =============================================================
    //                        MINTING LOGIC
    // =============================================================

    /**
     * @dev Public minting function with payment
     * @param quantity Number of tokens to mint
     */
    function mint(uint256 quantity) external payable nonReentrant {
        require(mintingEnabled, "Minting disabled");
        require(quantity > 0 && quantity <= maxBatchSize, "Invalid quantity");
        require(_currentIndex + quantity <= maxSupply + 1, "Exceeds max supply");
        require(msg.value >= mintPrice * quantity, "Insufficient payment");

        _batchMint(msg.sender, quantity);
    }

    /**
     * @dev Owner-only batch mint function (free)
     * @param to Address to mint tokens to
     * @param quantity Number of tokens to mint
     */
    function ownerMint(address to, uint256 quantity) external onlyOwner {
        require(quantity > 0, "Invalid quantity");
        require(_currentIndex + quantity <= maxSupply + 1, "Exceeds max supply");

        _batchMint(to, quantity);
    }

    /**
     * @dev Internal batch minting function
     * @param to Address to mint tokens to
     * @param quantity Number of tokens to mint
     */
    function _batchMint(address to, uint256 quantity) internal {
        uint256 startTokenId = _currentIndex;
        
        // Update balance once for the entire batch
        _balances[to] += quantity;
        
        // Mint tokens in batch
        for (uint256 i = 0; i < quantity; i++) {
            uint256 tokenId = startTokenId + i;
            
            // Store packed token data
            _packedTokenData[tokenId] = TokenData({
                owner: to,
                timestamp: uint96(block.timestamp)
            });
            
            // Add to owned tokens enumeration
            _ownedTokens[to].push(tokenId);
            _ownedTokensIndex[tokenId] = _ownedTokens[to].length - 1;
            
            emit Transfer(address(0), to, tokenId);
        }
        
        // Update current index
        _currentIndex += quantity;
        
        emit BatchMint(to, startTokenId, quantity);
    }

    // =============================================================
    //                        TOKEN LOGIC
    // =============================================================

    /**
     * @dev Returns the owner of a specific token
     */
    function ownerOf(uint256 tokenId) public view virtual override returns (address) {
        address owner = _packedTokenData[tokenId].owner;
        require(owner != address(0), "ERC721: invalid token ID");
        return owner;
    }

    function balanceOf(address owner) public view virtual override returns (uint256) {
        require(owner != address(0), "ERC721: address zero is not a valid owner");
        return _balances[owner];
    }

    function name() public view virtual override returns (string memory) {
        return _name;
    }

    function symbol() public view virtual override returns (string memory) {
        return _symbol;
    }

    function supportsInterface(
        bytes4 interfaceId
    ) public view virtual override(ERC165, IERC165) returns (bool) {
        return
            interfaceId == type(IERC721).interfaceId ||
            interfaceId == type(IERC721Metadata).interfaceId ||
            super.supportsInterface(interfaceId);
    }

    /**
     * @dev Returns the timestamp when a token was minted
     */
    function mintTimestamp(uint256 tokenId) public view returns (uint256) {
        return _packedTokenData[tokenId].timestamp;
    }

    /**
     * @dev Returns token URI for metadata
     */
    function tokenURI(uint256 tokenId) public view virtual override returns (string memory) {
        require(_exists(tokenId), "ERC721: URI query for nonexistent token");
        
        string memory baseURI = _baseURI();
        return bytes(baseURI).length > 0 
            ? string(abi.encodePacked(baseURI, tokenId.toString()))
            : "";
    }

    /**
     * @dev Returns base URI for token metadata
     */
    function _baseURI() internal view virtual returns (string memory) {
        return _baseTokenURI;
    }

    /**
     * @dev Checks if a token exists
     */
    function _exists(uint256 tokenId) internal view returns (bool) {
        return _packedTokenData[tokenId].owner != address(0);
    }

    /**
     * @dev Returns total number of tokens minted
     */
    function totalSupply() public view returns (uint256) {
        return _currentIndex - 1;
    }

    // =============================================================
    //                    ENUMERATION FUNCTIONS
    // =============================================================

    /**
     * @dev Returns token of owner by index
     */
    function tokenOfOwnerByIndex(address owner, uint256 index) public view returns (uint256) {
        require(index < balanceOf(owner), "ERC721: owner index out of bounds");
        return _ownedTokens[owner][index];
    }

    /**
     * @dev Returns all tokens owned by an address
     */
    function tokensOfOwner(address owner) public view returns (uint256[] memory) {
        return _ownedTokens[owner];
    }

    /**
     * @dev Returns paginated tokens owned by an address
     */
    function tokensOfOwnerPaginated(
        address owner, 
        uint256 offset, 
        uint256 limit
    ) public view returns (uint256[] memory tokens) {
        uint256[] storage ownerTokens = _ownedTokens[owner];
        uint256 ownerBalance = ownerTokens.length;
        
        if (offset >= ownerBalance) {
            return new uint256[](0);
        }
        
        uint256 length = limit;
        if (offset + limit > ownerBalance) {
            length = ownerBalance - offset;
        }
        
        tokens = new uint256[](length);
        for (uint256 i = 0; i < length; i++) {
            tokens[i] = ownerTokens[offset + i];
        }
    }

    // =============================================================
    //                    TRANSFER OVERRIDES
    // =============================================================

    // =============================================================
    //                        APPROVALS
    // =============================================================

    function approve(address to, uint256 tokenId) public virtual override {
        address owner = ownerOf(tokenId);
        require(to != owner, "ERC721: approval to current owner");
        require(
            _msgSender() == owner || isApprovedForAll(owner, _msgSender()),
            "ERC721: approve caller is not token owner or approved for all"
        );
        _tokenApprovals[tokenId] = to;
        emit Approval(owner, to, tokenId);
    }

    function getApproved(uint256 tokenId) public view virtual override returns (address) {
        require(_exists(tokenId), "ERC721: invalid token ID");
        return _tokenApprovals[tokenId];
    }

    function setApprovalForAll(address operator, bool approved) public virtual override {
        require(operator != _msgSender(), "ERC721: approve to caller");
        _operatorApprovals[_msgSender()][operator] = approved;
        emit ApprovalForAll(_msgSender(), operator, approved);
    }

    function isApprovedForAll(address owner, address operator) public view virtual override returns (bool) {
        return _operatorApprovals[owner][operator];
    }

    // =============================================================
    //                        TRANSFERS
    // =============================================================

    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public virtual override {
        require(_isApprovedOrOwner(_msgSender(), tokenId), "ERC721: transfer caller is not owner nor approved");
        _transfer(from, to, tokenId);
    }

    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public virtual override {
        safeTransferFrom(from, to, tokenId, "");
    }

    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes memory data
    ) public virtual override {
        require(_isApprovedOrOwner(_msgSender(), tokenId), "ERC721: transfer caller is not owner nor approved");
        _transfer(from, to, tokenId);
        require(
            _checkOnERC721Received(from, to, tokenId, data),
            "ERC721: transfer to non ERC721Receiver implementer"
        );
    }

    /**
     * @dev Internal transfer function with enumeration updates
     */
    function _transfer(
        address from,
        address to,
        uint256 tokenId
    ) internal virtual {
        require(ownerOf(tokenId) == from, "ERC721: transfer from incorrect owner");
        require(to != address(0), "ERC721: transfer to the zero address");

        // Clear approvals from the previous owner
        delete _tokenApprovals[tokenId];

        // Update balances
        _balances[from] -= 1;
        _balances[to] += 1;

        // Update packed token data
        _packedTokenData[tokenId].owner = to;

        // Update enumeration
        _removeTokenFromOwnerEnumeration(from, tokenId);
        _addTokenToOwnerEnumeration(to, tokenId);

        emit Transfer(from, to, tokenId);
    }

    /**
     * @dev Contracts receiving a token via safeTransferFrom must implement IERC721Receiver
     */
    function _checkOnERC721Received(
        address from,
        address to,
        uint256 tokenId,
        bytes memory data
    ) private returns (bool) {
        if (to.code.length == 0) return true; // EOAs can always receive

        try IERC721Receiver(to).onERC721Received(_msgSender(), from, tokenId, data) returns (bytes4 retval) {
            return retval == IERC721Receiver.onERC721Received.selector;
        } catch (bytes memory reason) {
            if (reason.length == 0) {
                revert("ERC721: transfer to non ERC721Receiver implementer");
            }
            assembly {
                revert(add(32, reason), mload(reason))
            }
        }
    }

    /**
     * @dev Remove token from owner enumeration
     */
    function _removeTokenFromOwnerEnumeration(address from, uint256 tokenId) private {
        uint256 lastTokenIndex = _ownedTokens[from].length - 1;
        uint256 tokenIndex = _ownedTokensIndex[tokenId];

        if (tokenIndex != lastTokenIndex) {
            uint256 lastTokenId = _ownedTokens[from][lastTokenIndex];
            _ownedTokens[from][tokenIndex] = lastTokenId;
            _ownedTokensIndex[lastTokenId] = tokenIndex;
        }

        _ownedTokens[from].pop();
        delete _ownedTokensIndex[tokenId];
    }

    /**
     * @dev Add token to owner enumeration
     */
    function _addTokenToOwnerEnumeration(address to, uint256 tokenId) private {
        _ownedTokensIndex[tokenId] = _ownedTokens[to].length;
        _ownedTokens[to].push(tokenId);
    }

    // =============================================================
    //                    ADMIN FUNCTIONS
    // =============================================================

    /**
     * @dev Update base URI for metadata
     */
    function setBaseURI(string calldata newBaseURI) external onlyOwner {
        _baseTokenURI = newBaseURI;
        emit BaseURIUpdated(newBaseURI);
    }

    /**
     * @dev Update mint price
     */
    function setMintPrice(uint256 newPrice) external onlyOwner {
        mintPrice = newPrice;
        emit MintPriceUpdated(newPrice);
    }

    /**
     * @dev Toggle minting enabled/disabled
     */
    function setMintingEnabled(bool enabled) external onlyOwner {
        mintingEnabled = enabled;
    }

    /**
     * @dev Update max batch size for minting
     */
    function setMaxBatchSize(uint256 newMaxBatchSize) external onlyOwner {
        require(newMaxBatchSize > 0, "Invalid batch size");
        maxBatchSize = newMaxBatchSize;
    }

    /**
     * @dev Withdraw contract balance
     */
    function withdraw() external onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");
        
        (bool success, ) = payable(owner()).call{value: balance}("");
        require(success, "Withdrawal failed");
    }

    /**
     * @dev Emergency withdraw ERC20 tokens
     */
    function withdrawToken(address token) external onlyOwner {
        IERC20(token).transfer(owner(), IERC20(token).balanceOf(address(this)));
    }

    // =============================================================
    //                        UTILITIES
    // =============================================================

    /**
     * @dev Returns next token ID to be minted
     */
    function nextTokenId() public view returns (uint256) {
        return _currentIndex;
    }

    /**
     * @dev Returns remaining mintable supply
     */
    function remainingSupply() public view returns (uint256) {
        return maxSupply - totalSupply();
    }

    /**
     * @dev Check if an address is approved or owner of a token
     */
    function _isApprovedOrOwner(address spender, uint256 tokenId) internal view virtual returns (bool) {
        require(_exists(tokenId), "ERC721: operator query for nonexistent token");
        address owner = ownerOf(tokenId);
        return (spender == owner || getApproved(tokenId) == spender || isApprovedForAll(owner, spender));
    }
}
