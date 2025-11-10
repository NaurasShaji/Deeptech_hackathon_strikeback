// Copy and paste these commands ONE BY ONE into Truffle console

// Step 1: Get the contract
let contract = await RewardsContract.deployed()

// Step 2: Register your wallet address
await contract.registerUser('0xa5e911f0036103fef51c1a10acde1cb784654f41')

// Step 3: Add test rewards
await contract.addPendingReward('0xa5e911f0036103fef51c1a10acde1cb784654f41', 'report-1', 'high')
await contract.addPendingReward('0xa5e911f0036103fef51c1a10acde1cb784654f41', 'report-2', 'medium')
await contract.addPendingReward('0xa5e911f0036103fef51c1a10acde1cb784654f41', 'report-3', 'low')
await contract.addPendingReward('0xa5e911f0036103fef51c1a10acde1cb784654f41', 'report-4', 'critical')

// Step 4: Approve some rewards (makes them "paid")
await contract.approveReward(0)  // Approves the first reward (high severity)
await contract.approveReward(1)  // Approves the second reward (medium severity)

// Step 5: Check your rewards (optional - to verify)
await contract.getTotalRewards('0xa5e911f0036103fef51c1a10acde1cb784654f41')
await contract.getPendingRewards('0xa5e911f0036103fef51c1a10acde1cb784654f41')

