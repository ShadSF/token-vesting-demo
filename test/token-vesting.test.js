const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("MyToken + TokenVesting", function () {
  let MyToken, TokenVesting;
  let token, vesting;
  let owner, alice;

  beforeEach(async function () {
    [owner, alice] = await ethers.getSigners();

    MyToken = await ethers.getContractFactory("MyToken");
    token = await MyToken.deploy();
    await token.waitForDeployment();

    TokenVesting = await ethers.getContractFactory("TokenVesting");
    vesting = await TokenVesting.deploy(await token.getAddress());
    await vesting.waitForDeployment();

    // Give vesting contract permission to send tokens
    await token.mint(owner.address, ethers.parseEther("1000"));
    await token.transfer(await vesting.getAddress(), ethers.parseEther("500"));
  });

  it("should create a vesting schedule and release tokens", async function () {
    const now = Math.floor(Date.now() / 1000);
    const start = now + 5; // start 5 seconds from now
    const duration = 10; // 10 seconds vesting

    await vesting.createVestingSchedule(alice.address, ethers.parseEther("100"), start, duration);

    // Try before vesting start
    await expect(vesting.connect(alice).release()).to.be.revertedWith("Nothing to release");

    // Fast forward half the duration
    await ethers.provider.send("evm_increaseTime", [duration / 2]);
    await ethers.provider.send("evm_mine");

    await vesting.connect(alice).release();
    const balance = await token.balanceOf(alice.address);
    expect(balance).to.be.gt(0);
  });
});