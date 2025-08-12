require("dotenv").config();
const { ethers } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();

  console.log("Deploying contracts with account:", await deployer.getAddress());
  const balance = await ethers.provider.getBalance(deployer.address);
  console.log("Account balance:", ethers.formatEther(balance), "ETH");

  // 1️⃣ Deploy MyToken (name, symbol, initialSupply)
  const tokenName = "My Token";
  const tokenSymbol = "MTK";
  const initialSupply = ethers.parseUnits("1000000", 18); // 1,000,000 tokens

  const MyToken = await ethers.getContractFactory("MyToken");
  const myToken = await MyToken.deploy(tokenName, tokenSymbol, initialSupply);
  await myToken.waitForDeployment();
  console.log("MyToken deployed to:", await myToken.getAddress());

  // 2️⃣ Deploy TokenVesting (token address)
  const TokenVesting = await ethers.getContractFactory("TokenVesting");
  const tokenVesting = await TokenVesting.deploy(await myToken.getAddress());
  await tokenVesting.waitForDeployment();
  console.log("TokenVesting deployed to:", await tokenVesting.getAddress());
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
