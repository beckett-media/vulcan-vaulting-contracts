// SPDX-License-Identifier: MIT
pragma solidity ^0.8.4;

import "@openzeppelin/contracts-upgradeable/token/ERC721/ERC721Upgradeable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC721/extensions/ERC721URIStorageUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/metatx/ERC2771ContextUpgradeable.sol";
import "@openzeppelin/contracts/token/ERC721/IERC721Receiver.sol";
import "./BeckettVaultCollection.sol";

/**
 * @title The contract handling the retrieval of assets
 */
contract RetrievalManager is
    Initializable,
    AccessControlUpgradeable,
    UUPSUpgradeable,
    ERC2771ContextUpgradeable,
    IERC721Receiver
{
    /* solhint-disable no-empty-blocks */

    bytes32 public constant OPERATOR_ROLE = keccak256("OPERATOR_ROLE");
    bytes32 public constant UPGRADER_ROLE = keccak256("UPGRADER_ROLE");

    /// @dev The BeckettVaultCollection contract
    BeckettVaultCollection private immutable _vault;

    /**
     * @dev The initializer modifier is to avoid someone initializing
     *      the implementation contract after deployment (proxy patterns)
     */
    constructor(address trustedForwarder_, address vaultAddress_)
        ERC2771ContextUpgradeable(trustedForwarder_)
        initializer
    {
        require(trustedForwarder_ != address(0), "Forwarder required");
        require(vaultAddress_ != address(0), "Vault required");

        _vault = BeckettVaultCollection(vaultAddress_);
    }

    function initialize() public initializer {
        __AccessControl_init();
        __UUPSUpgradeable_init();

        _grantRole(DEFAULT_ADMIN_ROLE, _msgSender());
        _grantRole(OPERATOR_ROLE, _msgSender());
        _grantRole(UPGRADER_ROLE, _msgSender());
    }

    /**
     * @notice Burns `tokenId`
     * @dev Must be called just after sending the Physical Asset back
     * @param tokenId_ The id of the token to burn in the vault
     */
    function burn(uint256 tokenId_) public onlyRole(OPERATOR_ROLE) {
        // only tokens owned by this contract can be burned
        require(_vault.ownerOf(tokenId_) == address(this), "Token not locked");

        _vault.burn(tokenId_);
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

    function onERC721Received(
        address caller_,
        address,
        uint256,
        bytes calldata
    ) external view returns (bytes4) {
        // only allow receiving through a call to this contract
        if (caller_ == address(this)) {
            return this.onERC721Received.selector;
        }

        // this is going to revert safeTransfer calls (check ERC721)
        return "";
    }

    function _authorizeUpgrade(address newImplementation) internal override onlyRole(UPGRADER_ROLE) {}
}
