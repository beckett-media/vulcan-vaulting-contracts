task('mint', 'Mint a token in the Vault')
  .addParam('to', "The owner's address")
  .addParam('id', 'The id of the token')
  .addParam('uri', 'The uri of the token metadata')
  .setAction(async (taskArgs) => {
    const account = web3.utils.toChecksumAddress(taskArgs.to);
    const tokenId = taskArgs.id;
    const uri = taskArgs.uri;

    const collection = await ethers.getContract('BeckettVaultCollection');

    console.log('Sending the transaction...');
    let tx = await collection.safeMint(account, tokenId, uri);

    console.log('Waiting for confirmation (mining)...');
    await tx.wait();

    console.log('NFT minted');
  });

module.exports = {};
