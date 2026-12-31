# Blockchain Loyalty System

**Htet Khaing Lin** · Contract-oriented Programming with Solidity · Remix IDE

I built a loyalty contract using Coffee Shop Coin (CSC) for a coffee shop where customers can share points. The accounting question was simple. If Alice gives Bob the last 10 points he needs for a coffee, how many points should the shop still owe its customers?

![Three combo sets give Bob 90 CSC. Alice earns 10 CSC and sends them to Bob. Bob redeems all 100 CSC for coffee, leaving zero outstanding.](ledger.svg)

**[Try the simulator](index.html)** · [Read the contract](contracts/Coffeepoint.sol) · [Review the tests](tests/Coffeepoint_test.sol) · [View the interface](contracts/ICoffeepoint.sol)

Download the repository, extract it and open `index.html` in a browser. The simulator is a separate JavaScript illustration of the rules. It keeps two sample accounts in memory and makes no blockchain transactions.

## Follow the points

Start with Bob selected. Award him three combo sets, switch to Alice, award one espresso and send Bob 10 CSC. Switch back to Bob and redeem a coffee.

| Action | Alice | Bob | Total CSC outstanding |
|---|---:|---:|---:|
| Bob buys three combo sets | 0 | 90 | 90 |
| Alice buys an espresso | 10 | 90 | 100 |
| Alice sends Bob 10 CSC | 0 | 100 | 100 |
| Bob redeems a coffee | 0 | 0 | 0 |

Only the shop owner can issue points. Issuing increases `totalSupply`, sharing changes two balances, and redemption removes points from circulation. The contract emits an event for each of these actions so an external application can reconstruct the transaction history.

## Business rules

| Menu item | CSC earned | Reward | CSC required |
|---|---:|---|---:|
| Espresso | 10 | Free coffee | 100 |
| Latte | 15 | Free dessert | 150 |
| Dessert | 15 | | |
| Combo set | 30 | | |

**Why track earnings separately from balances?** A customer who earns 150 CSC and spends them all has a zero balance but has already reached the daily limit. The contract stores earnings by address and UTC day in `earnedPerDay`. Spending or sending points cannot reopen the allowance. Incoming transfers do not count as purchases.

The deployer becomes the owner. Only that account can award points or hand control to another nonzero address. Customers can transfer positive whole amounts up to their balance. The simulator uses a fixed 10 CSC transfer for the example.

## Testing in Remix

The original coursework report records **7 passed, 0 failed** in the Solidity Unit Testing plugin. The submitted suite checks the following behavior.

| Scenario | Assertion |
|---|---|
| Coin details | Name and symbol match Coffee Shop Coin and CSC |
| Espresso | Customer balance and supply both rise to 10 |
| Transfer | The call succeeds and Bob receives 10 |
| Coffee redemption | Spending exactly 100 leaves a zero balance |
| Insufficient points | A redemption from an empty account reverts |
| Daily cap | After five combos, another espresso reverts |
| Ownership handover | Alice becomes the new owner |

To reproduce the test run, open [Remix](https://remix.ethereum.org/) and create a workspace.

1. Copy both files into `contracts/` and place `Coffeepoint_test.sol` in `tests/`. Preserve the filenames and capitalization.
2. Select Solidity 0.8.33 and a local Remix VM. Compile `contracts/Coffeepoint.sol`.
3. Activate Solidity Unit Testing, select the test file and run the suite. Remix supplies the two testing imports. Each test deploys a fresh contract.

## Prototype scope

The shop owner confirms purchases manually. The contract has no checkout integration and cannot verify that a drink was served. Customer retention is a business goal that would need purchase data to evaluate.

The next tests I would add are the two-customer example above, a check that redemption reduces supply, and a check that the former owner loses issuing rights after handover. The seven original tests remain unchanged.
