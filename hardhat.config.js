require('@ericnordelo/hardhat-upgrade');
require('@tenderly/hardhat-tenderly');
require('@nomiclabs/hardhat-ethers');
require('@nomiclabs/hardhat-waffle');
require('@nomiclabs/hardhat-web3');
require('@nomiclabs/hardhat-truffle5');
require('solidity-coverage');
require('hardhat-gas-reporter');
require('hardhat-contract-sizer');
require('hardhat-deploy');
require('./tasks/mint');
require('./tasks/set-token-uri');
require('./tasks/grant-operator');

require('dotenv').config();

const MUMBAI_PRIVATE_KEY_BECKETT = process.env.MUMBAI_PRIVATE_KEY_BECKETT;
const MUMBAI_RPC_URL = process.env.MUMBAI_RPC_URL;

module.exports = {
  networks: {
    hardhat: {
      tags: ['local'],
      allowUnlimitedContractSize: true,
    },
    localhost: {
      url: 'http://127.0.0.1:8545',
      tags: ['local'],
    },
    mumbai: {
      url: MUMBAI_RPC_URL,
      accounts: [MUMBAI_PRIVATE_KEY_BECKETT],
      tags: ['testnet'],
    },
  },
  upgradeable: {
    uups: ['BeckettVaultCollection', 'RetrievalManager'],
  },
  namedAccounts: {
    deployer: 0,
    user: 1,
    bob: 2,
    alice: 3,
    clau: 4,
  },
  gasReporter: {
    enabled: false,
  },
  mocha: {
    timeout: 999999,
  },
  solidity: {
    compilers: [
      {
        version: '0.8.11',
        settings: {
          optimizer: {
            enabled: true,
            runs: 200,
          },
        },
      },
    ],
  },
};
