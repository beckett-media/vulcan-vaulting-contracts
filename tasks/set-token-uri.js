task('set:uri', 'Changes a token URI')
  .addParam('tokenId', 'The id of the token')
  .addParam('uri', 'The new uri')
  .setAction(async (taskArgs) => {
    const address = (await deployments.get('BeckettVaultCollection')).address;

    const collection = await ethers.getContractAt('BeckettVaultCollection', address);

    console.log('Sending the transaction...');
    let tx = await collection.setTokenURI(taskArgs.tokenId, taskArgs.uri);

    console.log('Waiting for confirmation (mining)...');
    await tx.wait();

    console.log('URI updated');
  });

module.exports = {};
