// SPDX-License-Identifier: MIT
pragma solidity ^0.8.4;

import "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "./extensions/ERC721OnlyRegistry.sol";
import "./extensions/ERC721URIStorage.sol";

contract BeckettVaultRegistry is
    Initializable,
    ERC721OnlyRegistry,
    ERC721URIStorage,
    AccessControlUpgradeable,
    UUPSUpgradeable
{
    bytes32 public constant OPERATOR = keccak256("OPERATOR");
    bytes32 public constant UPGRADER = keccak256("UPGRADER");

    constructor() {
        _disableInitializers();
    }

    function initialize() public initializer {
        __ERC721_init("Beckett Centralized Registry", "BCR");
        __AccessControl_init();
        __UUPSUpgradeable_init();

        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(UPGRADER, msg.sender);
    }

    function safeMint(
        bytes32 to,
        uint256 tokenId,
        string memory uri
    ) public onlyRole(OPERATOR) {
        _mint(to, tokenId);
        _setTokenURI(tokenId, uri);
    }

    function transfer(
        bytes32 from,
        bytes32 to,
        uint256 tokenId
    ) external onlyRole(OPERATOR) {
        _transfer(from, to, tokenId);
    }

    function burn(uint256 tokenId) public onlyRole(OPERATOR) {
        _burn(tokenId);
    }

    // solhint-disable-next-line no-empty-blocks
    function _authorizeUpgrade(address newImplementation) internal override onlyRole(UPGRADER) {}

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
