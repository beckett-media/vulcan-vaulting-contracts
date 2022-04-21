const BeckettVaultCollection = artifacts.require('BeckettVaultCollection');
const RetrievalManager = artifacts.require('RetrievalManager');

const { shouldSupportInterfaces } = require('./helpers/SupportsInterface.behavior');
const { expectRevert, expectEvent, constants } = require('@openzeppelin/test-helpers');

contract('RetrievalManager', function () {
  beforeEach(async () => {
    await deployments.fixture(['retrieval_manager']);

    let deployment = await deployments.get('BeckettVaultCollection');
    this.vault = await BeckettVaultCollection.at(deployment.address);

    deployment = await deployments.get('RetrievalManager');
    this.retrievalManager = await RetrievalManager.at(deployment.address);
  });

  // check interfaces support
  shouldSupportInterfaces(['AccessControl']);

  describe('locking', () => {
    const sampleUri = 'mytoken.ipfs';
    const firstTokenId = 1;

    beforeEach(async () => {
      const { deployer } = await getNamedAccounts();
      await this.vault.safeMint(deployer, firstTokenId, sampleUri);
    });

    it('reverts with direct safeTransfers', async () => {
      const { deployer } = await getNamedAccounts();
      await expectRevert(
        this.vault.safeTransferFrom(deployer, retrievalManager.address, firstTokenId),
        'ERC721: transfer to non ERC721Receiver implementer'
      );
    });

    it('reverts to lock from non an owner', async () => {
      const { bob } = await getNamedAccounts();

      const hash = web3.utils.keccak256('hash');

      await expectRevert(this.retrievalManager.lock(firstTokenId, hash, { from: bob }), 'Only owner allowed');
    });

    it('allows to lock a NFT', async () => {
      const { deployer } = await getNamedAccounts();

      const hash = web3.utils.keccak256('hash');

      let tx = await this.retrievalManager.lock(firstTokenId, hash);

      // check the TokenLocked event
      expectEvent(tx, 'TokenLocked', {
        tokenId: '1',
        tokenHash: hash,
        owner: deployer,
      });

      // check the Transfer event
      await expectEvent.inTransaction(tx.tx, this.vault, 'Transfer', {
        tokenId: '1',
        from: deployer,
        to: this.retrievalManager.address,
      });
    });
  });

  describe('upgrade', () => {
    it("can't upgrade with wrong accounts", async () => {
      const { user } = await getNamedAccounts();

      const UPGRADER_ROLE = web3.utils.keccak256('UPGRADER_ROLE').toLowerCase();
      const revertMessage = `AccessControl: account ${user.toLowerCase()} is missing role ${UPGRADER_ROLE}`;

      await expectRevert(this.retrievalManager.upgradeTo(constants.ZERO_ADDRESS, { from: user }), revertMessage);
    });

    it('can upgrade with right account', async () => {
      const { deployer } = await getNamedAccounts();

      const newImplementation = await BeckettVaultCollection.new(deployer);

      const tx = await this.retrievalManager.upgradeTo(newImplementation.address, { from: deployer });

      expectEvent(tx, 'Upgraded', { implementation: newImplementation.address });
    });
  });
});
