const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("On-chain Game: Warrior & Cleric", function () {
  let GameManager, gm;
  beforeEach(async function () {
    GameManager = await ethers.getContractFactory("GameManager");
    gm = await GameManager.deploy();
    await gm.deployed();
  });

  it("deploys characters and runs demo flow", async function () {
    // create warrior and cleric
    await (await gm.createWarrior("Thorin", 100)).wait();
    await (await gm.createCleric("Elara", 80)).wait();

    const warriorAddr = await gm.characters(0);
    const clericAddr = await gm.characters(1);

    const Warrior = await ethers.getContractAt("Warrior", warriorAddr);
    const Cleric = await ethers.getContractAt("Cleric", clericAddr);

    // initial healths
    expect((await Warrior.health()).toNumber()).to.equal(100);
    expect((await Cleric.health()).toNumber()).to.equal(80);

    // perform demo: damage 20, heal 15
    await (await gm.demoHealFlow(warriorAddr, clericAddr, 20, 15)).wait();

    // warrior health should be 95 (100 -20 +15)
    expect((await Warrior.health()).toNumber()).to.equal(95);

    // cleric health remains unchanged by demo
    expect((await Cleric.health()).toNumber()).to.equal(80);
  });

  it("interfaces via owner restriction work: only owner (GameManager) can command attack/heal", async function () {
    await (await gm.createWarrior("A", 50)).wait();
    await (await gm.createCleric("B", 60)).wait();
    const wAddr = await gm.characters(0);
    const cAddr = await gm.characters(1);

    const Warrior = await ethers.getContractAt("Warrior", wAddr);
    const Cleric = await ethers.getContractAt("Cleric", cAddr);

    // Try to call attack directly from test signer (should revert)
    const [signer] = await ethers.getSigners();
    await expect(Warrior.connect(signer).attack(cAddr)).to.be.reverted;

    // But GameManager (owner) can call demoHealFlow without revert
    await expect(gm.demoHealFlow(wAddr, cAddr, 5, 5)).to.not.be.reverted;
  });
});
