const BeckettVaultCollection = artifacts.require('BeckettVaultCollection');

const { shouldSupportInterfaces } = require('./helpers/SupportsInterface.behavior');
const { expectRevert, expectEvent, constants } = require('@openzeppelin/test-helpers');

contract('BeckettVaultCollection', function () {
  const name = 'Beckett Vault';
  const symbol = 'bVAULT';

  beforeEach(async () => {
    await deployments.fixture(['vault_collection']);
    let deployment = await deployments.get('BeckettVaultCollection');

    this.token = await BeckettVaultCollection.at(deployment.address);
  });

  // check interfaces support
  shouldSupportInterfaces(['ERC165', 'ERC721', 'ERC721Metadata']);

  describe('metadata', () => {
    it('has a name', async () => {
      expect(await this.token.name()).to.be.equal(name);
    });

    it('has a symbol', async () => {
      expect(await this.token.symbol()).to.be.equal(symbol);
    });
  });

  describe('token URI', () => {
    const baseURI = '';
    const sampleUri = 'mytoken.ipfs';
    const firstTokenId = 1;

    beforeEach(async () => {
      const { deployer } = await getNamedAccounts();
      await this.token.safeMint(deployer, firstTokenId, sampleUri);
    });

    it('it is base plus token id by default', async () => {
      const { deployer } = await getNamedAccounts();

      await this.token.safeMint(deployer, 2, '');
      expect(await this.token.tokenURI(2)).to.be.equal(baseURI);
    });

    it('reverts when queried for non existent token id', async () => {
      const nonExistentTokenId = 10000;
      await expectRevert(this.token.tokenURI(nonExistentTokenId), 'ERC721URIStorage: URI query for nonexistent token');
    });

    it('base URI is added as a prefix to the token URI', async () => {
      expect(await this.token.tokenURI(firstTokenId)).to.be.equal(baseURI + sampleUri);
    });

    it('tokens can be burnt ', async () => {
      await this.token.burn(firstTokenId);

      await expectRevert(this.token.tokenURI(firstTokenId), 'ERC721URIStorage: URI query for nonexistent token');
    });
  });

  describe('upgrade', () => {
    it("can't upgrade with wrong accounts", async () => {
      const { user } = await getNamedAccounts();

      const UPGRADER_ROLE = web3.utils.keccak256('UPGRADER_ROLE').toLowerCase();
      const revertMessage = `AccessControl: account ${user.toLowerCase()} is missing role ${UPGRADER_ROLE}`;

      await expectRevert(this.token.upgradeTo(constants.ZERO_ADDRESS, { from: user }), revertMessage);
    });

    it('can upgrade with right account', async () => {
      const { deployer } = await getNamedAccounts();

      const newImplementation = await BeckettVaultCollection.new();

      const tx = await this.token.upgradeTo(newImplementation.address, { from: deployer });

      expectEvent(tx, 'Upgraded', { implementation: newImplementation.address });
    });
  });
});
