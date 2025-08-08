const hre = require("hardhat");

async function main() {
    const MyNFTCollection = await hre.ethers.getContractFactory("MyNFTCollection");
    
    const nft = await MyNFTCollection.deploy(
        "Caleb NFT",           
        "Caleb",                      
        "" 
    );

    await nft.deployed();
    console.log("NFT Contract deployed to:", nft.address);
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});