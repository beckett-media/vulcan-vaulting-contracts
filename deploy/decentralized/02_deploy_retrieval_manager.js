module.exports = async ({ getNamedAccounts, deployments }) => {
  const { deploy } = deployments;
  const { deployer } = await getNamedAccounts();

  // get previously deployed contracts
  const forwarder = await ethers.getContract('MinimalForwarder');
  const vault = await ethers.getContract('BeckettVaultCollection');

  // this contract is upgradeable through uups (EIP-1822)
  const manager = await deploy('RetrievalManager', {
    from: deployer,
    proxy: {
      proxyContract: 'UUPSProxy',
      execute: {
        init: {
          methodName: 'initialize',
          args: [],
        },
      },
    },
    log: true,
    args: [forwarder.address, vault.address],
  });

  if (manager.newlyDeployed) {
    const tx = await vault.initialize(manager.address);
    await tx.wait();
  }
};

module.exports.tags = ['retrieval_manager', 'decentralized'];
module.exports.dependencies = ['trusted_forwarder', 'vault_collection'];
