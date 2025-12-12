const hre = require("hardhat");

async function main() {
  const GameManager = await hre.ethers.getContractFactory("GameManager");
  const gm = await GameManager.deploy();
  await gm.deployed();
  console.log("GameManager deployed to:", gm.address);

  // Create characters
  const tx1 = await gm.createWarrior("Thorin", 100);
  await tx1.wait();
  const tx2 = await gm.createCleric("Elara", 80);
  await tx2.wait();

  const addr0 = await gm.characters(0);
  const addr1 = await gm.characters(1);
  console.log("Warrior at:", addr0);
  console.log("Cleric at:", addr1);

  // demo: damage then heal
  await gm.demoHealFlow(addr0, addr1, 20, 15);
  console.log("Demo performed");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
