# Token Vesting Demo

A Hardhat-based Ethereum project demonstrating the deployment of an **ERC-20 token** and a **Token Vesting** smart contract on the Sepolia testnet.

## Overview

This project includes:
- **MyToken.sol** — ERC-20 token with burn, pause, and mint functionality (OpenZeppelin).
- **TokenVesting.sol** — Vesting contract that releases tokens over time to a beneficiary.
- Deployment and verification scripts for Sepolia.

## Deployed & Verified (Sepolia)

- **MyToken (ERC-20)**
  - Address: `0xaCc2E3949f5CF6EfCc44Cc217F48d7DF5571ef4f`
  - Etherscan: https://sepolia.etherscan.io/address/0xaCc2E3949f5CF6EfCc44Cc217F48d7DF5571ef4f#code

- **TokenVesting**
  - Address: `0xd3140870aAb4ef3012d52bd582f21C1934a3ef5a`
  - Etherscan: https://sepolia.etherscan.io/address/0xd3140870aAb4ef3012d52bd582f21C1934a3ef5a#code

## Tech Stack
- Solidity `^0.8.20`
- Hardhat + Ethers.js
- OpenZeppelin Contracts
- Alchemy (RPC) on **Sepolia**
- Etherscan (verification)

## Project Structure
