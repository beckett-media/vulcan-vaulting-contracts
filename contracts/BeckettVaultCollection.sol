// SPDX-License-Identifier: MIT
pragma solidity ^0.8.4;

import "@openzeppelin/contracts-upgradeable/token/ERC721/ERC721Upgradeable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC721/extensions/ERC721URIStorageUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/metatx/ERC2771ContextUpgradeable.sol";

/**
 * @title The Vault collection contract, representing the stored assets
 */
contract BeckettVaultCollection is
    Initializable,
    ERC721Upgradeable,
    ERC721URIStorageUpgradeable,
    AccessControlUpgradeable,
    UUPSUpgradeable,
    ERC2771ContextUpgradeable
{
    /* solhint-disable no-empty-blocks */

    bytes32 public constant OPERATOR_ROLE = keccak256("OPERATOR_ROLE");
    bytes32 public constant UPGRADER_ROLE = keccak256("UPGRADER_ROLE");

    /// @notice the owner of the collection (only for OpenSea integration purpose)
    address public owner;

    /**
     * @dev The initializer modifier is to avoid someone initializing
     *      the implementation contract after deployment (proxy patterns)
     */
    constructor(address trustedForwarder_) ERC2771ContextUpgradeable(trustedForwarder_) initializer {}

    function initialize() public initializer {
        owner = _msgSender();

        __ERC721_init("Beckett Vault", "bVAULT");
        __ERC721URIStorage_init();
        __AccessControl_init();
        __UUPSUpgradeable_init();

        _grantRole(DEFAULT_ADMIN_ROLE, _msgSender());
        _grantRole(OPERATOR_ROLE, _msgSender());
        _grantRole(UPGRADER_ROLE, _msgSender());
    }

    function _baseURI() internal pure override returns (string memory) {
        return "";
    }

    /**
     * @notice Mints a new token
     * @param to_ The receiver
     * @param tokenId_ The Id to mint
     * @param uri_ The URI of the minted token
     */
    function safeMint(
        address to_,
        uint256 tokenId_,
        string memory uri_
    ) public onlyRole(OPERATOR_ROLE) {
        require(tokenId_ > 0, "Zero reserved for integrations");

        _safeMint(to_, tokenId_);
        _setTokenURI(tokenId_, uri_);
    }

    /**
     * @notice Burns `tokenId`
     * @param tokenId_ The id of the token to burn
     */
    function burn(uint256 tokenId_) public onlyRole(OPERATOR_ROLE) {
        _burn(tokenId_);
    }

    // The following functions are overrides required by Solidity.

    function _burn(uint256 tokenId_) internal override(ERC721Upgradeable, ERC721URIStorageUpgradeable) {
        super._burn(tokenId_);
    }

    function tokenURI(uint256 tokenId_)
        public
        view
        override(ERC721Upgradeable, ERC721URIStorageUpgradeable)
        returns (string memory)
    {
        return ERC721URIStorageUpgradeable.tokenURI(tokenId_);
    }

    function _msgSender()
        internal
        view
        virtual
        override(ContextUpgradeable, ERC2771ContextUpgradeable)
        returns (address sender)
    {
        return ERC2771ContextUpgradeable._msgSender();
    }

    function _msgData()
        internal
        view
        virtual
        override(ContextUpgradeable, ERC2771ContextUpgradeable)
        returns (bytes calldata)
    {
        return ERC2771ContextUpgradeable._msgData();
    }

    function supportsInterface(bytes4 interfaceId_)
        public
        view
        override(ERC721Upgradeable, AccessControlUpgradeable)
        returns (bool)
    {
        return super.supportsInterface(interfaceId_);
    }

    function _authorizeUpgrade(address newImplementation) internal override onlyRole(UPGRADER_ROLE) {}
}
