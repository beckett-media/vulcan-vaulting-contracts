// SPDX-License-Identifier: MIT
pragma solidity ^0.8.11;

import "@openzeppelin/contracts-upgradeable/token/ERC721/ERC721Upgradeable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC721/extensions/ERC721URIStorageUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/metatx/ERC2771ContextUpgradeable.sol";
import "./extensions/NativeMetaTransaction.sol";

/**
 * @title The Vault collection contract, representing the stored assets
 */
contract BeckettVaultCollection is
    Initializable,
    ERC721Upgradeable,
    ERC721URIStorageUpgradeable,
    AccessControlUpgradeable,
    UUPSUpgradeable,
    ERC2771ContextUpgradeable,
    NativeMetaTransaction
{
    /* solhint-disable no-empty-blocks */

    bytes32 public constant OPERATOR_ROLE = keccak256("OPERATOR_ROLE");
    bytes32 public constant UPGRADER_ROLE = keccak256("UPGRADER_ROLE");

    /// @notice The owner of the collection (only for OpenSea integration purpose)
    address public owner;

    /// @dev The address of the RetrievalManager
    address private _retrievalManager;

    /// @dev A mapping to avoid minting the same id twice after burn
    mapping(uint256 => bool) private _isIdUsed;

    /**
     * @dev Modifier to make method signature more explicit
     */
    modifier onlyRetrievalManager() {
        require(msg.sender == _retrievalManager, "Only RetrievalManager allowed");
        _;
    }

    /**
     * @dev The initializer modifier is to avoid someone initializing
     *      the implementation contract after deployment (proxy patterns)
     */
    constructor(address trustedForwarder_) ERC2771ContextUpgradeable(trustedForwarder_) initializer {
        require(trustedForwarder_ != address(0), "Forwarder required");
    }

    function initialize(address retrievalManager_) public initializer {
        require(retrievalManager_ != address(0), "Retrieval manager required");

        _retrievalManager = retrievalManager_;
        owner = _msgSender();

        __ERC721_init("Beckett Vault", "bVAULT");
        __EIP712_init("Beckett Vault");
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
    ) external onlyRole(OPERATOR_ROLE) {
        require(!_isIdUsed[tokenId_], "Attempt to reuse an Id");
        require(tokenId_ > 0, "Zero reserved for integrations");

        // mark the Id as used
        _isIdUsed[tokenId_] = true;

        _safeMint(to_, tokenId_);
        _setTokenURI(tokenId_, uri_);
    }

    /**
     * @notice Burns `tokenId`
     * @dev Only callable from RetrievalManager
     * @param tokenId_ The id of the token to burn
     */
    function burn(uint256 tokenId_) public onlyRetrievalManager {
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
        if (msg.sender == address(this)) {
            bytes memory array = msg.data;
            uint256 index = msg.data.length;

            // solhint-disable-next-line no-inline-assembly
            assembly {
                // load the 32 bytes word from memory with the address on the lower 20 bytes, and mask those.
                sender := and(mload(add(array, index)), 0xffffffffffffffffffffffffffffffffffffffff)
            }
        } else {
            return ERC2771ContextUpgradeable._msgSender();
        }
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

    /**
     * Override isApprovedForAll to auto-approve OS's proxy contract
     */
    function isApprovedForAll(address _owner, address _operator)
        public
        view
        override
        returns (bool isOperator)
    {
        // if RetrievalManager Address is detected, auto-return true
        if (_operator == _retrievalManager) {
            return true;
        }

        // if OpenSea's ERC721 Proxy Address is detected, auto-return true
        if (_operator == address(0x58807baD0B376efc12F5AD86aAc70E78ed67deaE)) {
            return true;
        }

        // otherwise, use the default ERC721.isApprovedForAll()
        return super.isApprovedForAll(_owner, _operator);
    }

    function retrievalManager() external view returns (address) {
        return _retrievalManager;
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
