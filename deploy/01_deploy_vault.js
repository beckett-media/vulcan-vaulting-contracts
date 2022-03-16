module.exports = async ({ getNamedAccounts, deployments }) => {
  const { deploy } = deployments;
  const { deployer } = await getNamedAccounts();

  // get previously deployed contracts
  const forwarder = await ethers.getContract('MinimalForwarder');

  // this contract is upgradeable through uups (EIP-1822)
  await deploy('BeckettVaultCollection', {
    from: deployer,
    proxy: {
      proxyContract: 'UUPSProxy',
    },
    log: true,
    args: [forwarder.address],
  });
};

module.exports.tags = ['vault_collection'];
module.exports.dependencies = ['trusted_forwarder'];
