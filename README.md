# Blockchain Loyalty System

**Htet Khaing Lin** · Solidity · Remix IDE · 7 unit tests passed in Remix

What if a friend could send you the last 10 points you needed for a free coffee?

I built **Coffee Shop Coin (CSC)**, a Solidity smart contract that lets coffee shop customers earn, share and redeem loyalty points. The key design challenge was keeping the shop’s total outstanding points accurate when customers share them.

I developed this prototype during **International Week at Prague University of Economics and Business (VŠE)** as part of *Contract-oriented Programming with Solidity*, taught by **Prof. Dr.-Ing. Tobias Fertig** from Technische Hochschule Würzburg-Schweinfurt (THWS).

[Read the contract](contracts/Coffeepoint.sol) · [View the interface](contracts/ICoffeepoint.sol) · [Review the tests](tests/Coffeepoint_test.sol) · [Try the simulator](#follow-the-points)

## How the smart contract works

The shop owner records a purchase. Before issuing points, the contract checks whether the award would push that customer above 150 CSC for the day. Once points are in the customer’s account, the customer can transfer them to someone else or redeem them for a reward.

<a href="docs/Blockchain-Loyalty-System-Flowchart.png"><img src="docs/Blockchain-Loyalty-System-Flowchart.png" width="640" alt="The contract rejects awards above the daily cap. Valid awards increase supply, transfers preserve supply, and redemptions reduce supply."></a>

| Action | Contract event | Effect on total supply |
|---|---|---|
| Owner awards points | `PointsEarned` | Increases by the award |
| Customer shares points | `PointsTransferred` | Unchanged |
| Customer redeems a reward | `RewardRedeemed` | Decreases by the reward cost |

An external application can use these events to reconstruct transaction history.

## Follow the points

![Three combo sets give Bob 90 CSC. Alice earns 10 CSC and sends them to Bob. Bob redeems all 100 CSC for coffee, leaving zero outstanding.](ledger.svg)

Download the repository, extract it and open [`index.html`](index.html) in a browser. The JavaScript simulator keeps two sample accounts in memory and makes no blockchain transactions.

Start with Bob selected. Award him three combo sets, switch to Alice, award one espresso and send Bob 10 CSC. Switch back to Bob and redeem a coffee.

| Action | Alice | Bob | Total CSC outstanding |
|---|---:|---:|---:|
| Bob buys three combo sets | 0 | 90 | 90 |
| Alice buys an espresso | 10 | 90 | 100 |
| Alice sends Bob 10 CSC | 0 | 100 | 100 |
| Bob redeems a coffee | 0 | 0 | 0 |

## Business rules

| Menu item | CSC earned | Reward | CSC required |
|---|---:|---|---:|
| Espresso | 10 | Free coffee | 100 |
| Latte | 15 | Free dessert | 150 |
| Dessert | 15 | | |
| Combo set | 30 | | |

**Why track earnings separately from balances?** A customer who earns 150 CSC and spends them all has a zero balance but has already reached the daily limit. The contract stores earnings by address and UTC day in `earnedPerDay`. Spending or sending points cannot reopen the allowance. Incoming transfers do not count as purchases.

The deployer is the first owner. Only the current owner can award points or hand control to another nonzero address. Customers can transfer positive whole amounts up to their balance. The simulator uses a fixed 10 CSC transfer for the example.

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
