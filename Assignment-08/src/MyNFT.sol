// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract MyNFT is ERC721, Ownable {
    uint256 private _nextTokenId;

    string private _baseTokenURI;

    event NFTMinted(address indexed to, uint256 indexed tokenId);

    constructor(string memory name_, string memory symbol_, string memory baseURI_)
        ERC721(name_, symbol_)
        Ownable(msg.sender)
    {
        _baseTokenURI = baseURI_;
        _nextTokenId = 1;
    }

    // Only contract owner can mint NFTs
    function mintNFT(address to) external onlyOwner returns (uint256) {
        require(to != address(0), "Invalid recipient");

        uint256 tokenId = _nextTokenId;

        _nextTokenId++;

        _safeMint(to, tokenId);

        emit NFTMinted(to, tokenId);

        return tokenId;
    }

    // Returns the next available token ID
    function nextTokenId() external view returns (uint256) {
        return _nextTokenId;
    }

    // Returns the NFT metadata URI
    function _baseURI() internal view override returns (string memory) {
        return _baseTokenURI;
    }

    // Owner can update metadata base URI
    function setBaseURI(string calldata newBaseURI) external onlyOwner {
        _baseTokenURI = newBaseURI;
    }
}
