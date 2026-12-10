# Comprehensive NFT Marketplace

A production-ready NFT marketplace supporting multiple trading mechanisms, royalties, and advanced features like auctions, offers, and bundle sales.

## Features

- **Multiple Sale Types**: Fixed price, auctions, offers, bundles
- **Royalty System**: EIP-2981 compliant creator royalties
- **Multi-Token Support**: ETH and ERC-20 payments
- **Security Features**: Reentrancy protection, access controls
- **Gas Optimization**: Efficient storage and operations
- **Upgradeable**: Proxy pattern for future improvements

## Contract Architecture

The full, compilable contract is in [NFTMarketplace.sol](./NFTMarketplace.sol).


## Deployment and Setup

### Deployment Script
```javascript
const { ethers } = require("hardhat");

async function main() {
    const [deployer] = await ethers.getSigners();
    
    console.log("Deploying NFTMarketplace with account:", deployer.address);
    
    const NFTMarketplace = await ethers.getContractFactory("NFTMarketplace");
    const marketplace = await NFTMarketplace.deploy(deployer.address);
    
    await marketplace.deployed();
    console.log("NFTMarketplace deployed to:", marketplace.address);
    
    // Setup supported tokens
    const USDC = "0xA0b86a33E6417C00B87DEE1493C38C98b3fE0B8C"; // Example USDC address
    await marketplace.setSupportedToken(USDC, true);
    
    console.log("Marketplace setup complete!");
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
```

### Usage Examples

#### List an NFT
```javascript
const duration = 7 * 24 * 60 * 60; // 7 days
await marketplace.listItem(
    nftContract.address,
    tokenId,
    ethers.utils.parseEther("1"), // 1 ETH
    ethers.constants.AddressZero, // ETH payment
    duration
);
```

#### Create Auction
```javascript
await marketplace.createAuction(
    nftContract.address,
    tokenId,
    ethers.utils.parseEther("0.5"), // Start price
    ethers.utils.parseEther("1"),   // Reserve price
    duration,
    ethers.constants.AddressZero    // ETH payment
);
```

#### Make Offer
```javascript
await marketplace.makeOffer(
    nftContract.address,
    tokenId,
    ethers.utils.parseEther("0.8"), // Offer amount
    ethers.constants.AddressZero,   // ETH payment
    duration,
    { value: ethers.utils.parseEther("0.8") }
);
```

This marketplace contract provides a comprehensive foundation for NFT trading with production-ready features and security measures.