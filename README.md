# On-chain Game: Warrior & Cleric (Hardhat)

This repository contains a simple Solidity Hardhat project that demonstrates:
- Abstract contracts (`GameCharacter`)
- Interfaces (`IAttackable`, `IHealable`)
- Contract-to-contract interactions (Warrior attacking, Cleric healing)
- A `GameManager` contract which deploys characters and demonstrates a demo flow.

## Quick start

```bash
# 1) install dependencies
npm install

# 2) run tests (uses Hardhat network)
npx hardhat test

# 3) compile
npx hardhat compile

# 4) deploy locally (Hardhat node must be running)
npx hardhat node
# in another terminal:
npm run deploy:local
