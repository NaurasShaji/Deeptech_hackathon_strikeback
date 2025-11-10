const RewardsContract = artifacts.require("RewardsContract");

module.exports = function (deployer) {
  deployer.deploy(RewardsContract);
};

