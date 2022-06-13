// SPDX-License-Identifier: MIT
pragma solidity ^0.8.4;

import "@openzeppelin/contracts-upgradeable/token/ERC721/extensions/ERC721URIStorageUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "./extensions/ERC721OnlyRegistry.sol";
import "./extensions/ERC721URIStorage.sol";

contract BeckettVaultRegistry is
    Initializable,
    ERC721OnlyRegistry,
    ERC721URIStorage,
    OwnableUpgradeable,
    UUPSUpgradeable
{
    constructor() {
        _disableInitializers();
    }

    function initialize() public initializer {
        __ERC721_init("Beckett Centralized Registry", "BCR");
        __Ownable_init();
        __UUPSUpgradeable_init();
    }

    function safeMint(
        bytes32 to,
        uint256 tokenId,
        string memory uri
    ) public onlyOwner {
        _mint(to, tokenId);
        _setTokenURI(tokenId, uri);
    }

    function transfer(
        bytes32 from,
        bytes32 to,
        uint256 tokenId
    ) external onlyOwner {
        _transfer(from, to, tokenId);
    }

    function burn(uint256 tokenId) public onlyOwner {
        _burn(tokenId);
    }

    // solhint-disable-next-line no-empty-blocks
    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}

    // The following functions are overrides required by Solidity.

    function _burn(uint256 tokenId) internal override(ERC721OnlyRegistry, ERC721URIStorage) {
        super._burn(tokenId);
    }

    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721OnlyRegistry, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }
}
