/**
 * mumbai relayer: 0x18003c4f9eeae987b3899fe5136c85305e0e6749
 * stage relayer: 0xb9e2ce59feb1848db71fc31304db613a9fe1bbf9
 * prod relayer(mint): 0xe000e4235975851085c0cd48fe1b207bd06b1c27
 * prod relayer(burn): 0xc125a594974308f952b56948d2871318c49ab796
 */
task('operator:grant', 'Grant operator role to an address')
  .addParam('operator', "The operator's address")
  .setAction(async (taskArgs) => {
    const operator = web3.utils.toChecksumAddress(taskArgs.operator);
    const collection = await ethers.getContract('BeckettVaultCollection');
    const OPERATOR_ROLE = web3.utils.keccak256('OPERATOR_ROLE');

    console.log(`Sending the transaction to NFT token contract ${collection.address} ...`);
    var tx = await collection.grantRole(OPERATOR_ROLE, operator);
    console.log(`Transaction hash: ${tx.hash}`);
    console.log('Waiting for confirmation (granting)...');
    await tx.wait();

    const retrievalManager = await ethers.getContract('RetrievalManager');
    console.log(`Sending the transaction to retrieval manager ${retrievalManager.address} ...`);
    tx = await retrievalManager.grantRole(OPERATOR_ROLE, operator);
    console.log(`Transaction hash: ${tx.hash}`);
    console.log('Waiting for confirmation (granting)...');
    await tx.wait();

    console.log('All roles operator granted');
  });

module.exports = {};
