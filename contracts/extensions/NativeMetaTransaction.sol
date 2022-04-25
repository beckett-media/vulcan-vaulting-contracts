//SPDX-License-Identifier: MIT
pragma solidity ^0.8.11;

import "./EIP712Base.sol";

/**
 * https://github.com/maticnetwork/pos-portal/blob/master/contracts/common/NativeMetaTransaction.sol
 */
contract NativeMetaTransaction is EIP712Base {
    /* solhint-disable avoid-low-level-calls */
    bytes32 private constant META_TRANSACTION_TYPEHASH =
        keccak256(bytes("MetaTransaction(uint256 nonce,address from,bytes functionSignature)"));

    mapping(address => uint256) private _nonces;

    event MetaTransactionExecuted(
        address userAddress,
        address payable relayerAddress,
        bytes functionSignature
    );

    /*
     * Meta transaction structure.
     * No point of including value field here as if user is doing value transfer then he has the funds to pay for gas
     * He should call the desired function directly in that case.
     */
    struct MetaTransaction {
        uint256 nonce;
        address from;
        bytes functionSignature;
    }

    /// @dev Set internal to temporary deactivate gasless transfers
    function executeMetaTransaction(
        address userAddress_,
        bytes memory functionSignature_,
        bytes32 r,
        bytes32 s,
        uint8 v
    ) public returns (bytes memory) {
        MetaTransaction memory metaTx = MetaTransaction({
            nonce: _nonces[userAddress_],
            from: userAddress_,
            functionSignature: functionSignature_
        });

        require(_verify(userAddress_, metaTx, r, s, v), "Signer and signature do not match");

        // increase nonce for user (to avoid re-use)
        _nonces[userAddress_] = _nonces[userAddress_] + 1;

        emit MetaTransactionExecuted(userAddress_, payable(msg.sender), functionSignature_);

        // append userAddress at the end to extract it from calling context
        (bool success, bytes memory returnData) = address(this).call(
            abi.encodePacked(functionSignature_, userAddress_)
        );

        require(success, "Function call not successful");

        return returnData;
    }

    function _hashMetaTransaction(MetaTransaction memory metaTx_) internal pure returns (bytes32) {
        return
            keccak256(
                abi.encode(
                    META_TRANSACTION_TYPEHASH,
                    metaTx_.nonce,
                    metaTx_.from,
                    keccak256(metaTx_.functionSignature)
                )
            );
    }

    function getNonce(address user_) public view returns (uint256 nonce) {
        nonce = _nonces[user_];
    }

    function _verify(
        address signer_,
        MetaTransaction memory metaTx_,
        bytes32 r,
        bytes32 s,
        uint8 v
    ) internal view returns (bool) {
        require(signer_ != address(0), "NativeMetaTransaction: INVALID_SIGNER");
        return signer_ == ecrecover(toTypedMessageHash(_hashMetaTransaction(metaTx_)), v, r, s);
    }
}
