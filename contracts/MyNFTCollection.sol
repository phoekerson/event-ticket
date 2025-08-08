// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Counters.sol";

contract MyNFTCollection is ERC721, ERC721URIStorage, Ownable {
    using Counters for Counters.Counter;
    
    Counters.Counter private _tokenIdCounter;
    
    // Maximum supply of NFTs
    uint256 public constant MAX_SUPPLY = 10000;
    
    // Mint price in wei (0.01 ETH = 10^16 wei)
    uint256 public mintPrice = 0.01 ether;
    
    // Base URI for metadata
    string private _baseTokenURI;
    
    // Mapping to track how many tokens each address has minted
    mapping(address => uint256) public mintedCount;
    
    // Maximum mints per address
    uint256 public maxMintsPerAddress = 5;
    
    // Sale state
    bool public saleActive = false;
    
    // Events
    event TokenMinted(address indexed to, uint256 indexed tokenId, string tokenURI);
    event SaleStateChanged(bool active);
    event MintPriceChanged(uint256 newPrice);
    
    constructor(
        string memory name,
        string memory symbol,
        string memory baseURI
    ) ERC721(name, symbol) {
        _baseTokenURI = baseURI;
        // Start token IDs at 1 instead of 0
        _tokenIdCounter.increment();
    }
    
    // Mint function for public use
    function mint(address to, string memory uri) public payable {
        require(saleActive, "Sale is not active");
        require(msg.value >= mintPrice, "Insufficient payment");
        require(_tokenIdCounter.current() <= MAX_SUPPLY, "Max supply reached");
        require(mintedCount[to] < maxMintsPerAddress, "Max mints per address exceeded");
        
        uint256 tokenId = _tokenIdCounter.current();
        _tokenIdCounter.increment();
        mintedCount[to]++;
        
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);
        
        emit TokenMinted(to, tokenId, uri);
    }
    
    // Batch mint function
    function batchMint(address to, string[] memory uris) public payable {
        require(saleActive, "Sale is not active");
        require(uris.length > 0, "Must mint at least one token");
        require(msg.value >= mintPrice * uris.length, "Insufficient payment");
        require(_tokenIdCounter.current() + uris.length - 1 <= MAX_SUPPLY, "Would exceed max supply");
        require(mintedCount[to] + uris.length <= maxMintsPerAddress, "Would exceed max mints per address");
        
        for (uint256 i = 0; i < uris.length; i++) {
            uint256 tokenId = _tokenIdCounter.current();
            _tokenIdCounter.increment();
            
            _safeMint(to, tokenId);
            _setTokenURI(tokenId, uris[i]);
            
            emit TokenMinted(to, tokenId, uris[i]);
        }
        
        mintedCount[to] += uris.length;
    }
    
    // Owner-only mint function (for airdrops, team allocation, etc.)
    function ownerMint(address to, string memory uri) public onlyOwner {
        require(_tokenIdCounter.current() <= MAX_SUPPLY, "Max supply reached");
        
        uint256 tokenId = _tokenIdCounter.current();
        _tokenIdCounter.increment();
        
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);
        
        emit TokenMinted(to, tokenId, uri);
    }
    
    // Get total number of tokens minted
    function totalSupply() public view returns (uint256) {
        return _tokenIdCounter.current() - 1; // Subtract 1 because we start at 1
    }
    
    // Toggle sale state
    function toggleSale() public onlyOwner {
        saleActive = !saleActive;
        emit SaleStateChanged(saleActive);
    }
    
    // Set mint price
    function setMintPrice(uint256 _mintPrice) public onlyOwner {
        mintPrice = _mintPrice;
        emit MintPriceChanged(_mintPrice);
    }
    
    // Set max mints per address
    function setMaxMintsPerAddress(uint256 _maxMints) public onlyOwner {
        maxMintsPerAddress = _maxMints;
    }
    
    // Set base URI for metadata
    function setBaseURI(string memory baseURI) public onlyOwner {
        _baseTokenURI = baseURI;
    }
    
    // Withdraw contract balance
    function withdraw() public onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");
        
        (bool success, ) = payable(owner()).call{value: balance}("");
        require(success, "Withdrawal failed");
    }
    
    // Override required functions
    function _burn(uint256 tokenId) internal override(ERC721, ERC721URIStorage) {
        super._burn(tokenId);
    }
    
    function tokenURI(uint256 tokenId) public view override(ERC721, ERC721URIStorage) returns (string memory) {
        return super.tokenURI(tokenId);
    }
    
    function _baseURI() internal view override returns (string memory) {
        return _baseTokenURI;
    }
    
    function supportsInterface(bytes4 interfaceId) public view override(ERC721, ERC721URIStorage) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}