const { time } = require('@openzeppelin/test-helpers');

const networkConfig = {
  1337: {
    name: 'localhost',
  },
  31337: {
    name: 'hardhat',
    defaultProtocolParameters: {
      votingPeriod_: String(time.duration.minutes(2)),
      maxOwnersToDistributeAutomatically_: 10,
    },
  },
  56: {
    name: 'bsc',
  },
  80001: {
    name: 'mumbai',
    ownersCollection: '0x75480f7142211d00cA081cF86Ca019bDd6089941',
    defaultProtocolParameters: {
      votingPeriod_: String(time.duration.minutes(2)),
      maxOwnersToDistributeAutomatically_: 10,
    },
  },
  137: {
    name: 'polygon',
  },
};

module.exports = {
  networkConfig,
};
