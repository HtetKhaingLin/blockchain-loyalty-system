// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import "remix_tests.sol";
import "remix_accounts.sol";
import "../contracts/Coffeepoint.sol";

contract CoffeePointsTest {
    CoffeePoints token;

    address owner;
    address alice;
    address bob;

    function beforeEach() public {
        token = new CoffeePoints();
        owner = address(this);
        alice = TestsAccounts.getAccount(1);
        bob = TestsAccounts.getAccount(2);
    }

    function testCoinInfo() public {
        Assert.equal(token.name(), "Coffee Shop Coin", "Wrong name");
        Assert.equal(token.symbol(), "CSC", "Wrong symbol");
    }

    function testRewardPoints() public {
        token.rewardEspresso(alice);
        Assert.equal(token.balanceOf(alice), 10, "Alice should have 10 coins");
        Assert.equal(token.totalSupply(), 10, "Total supply should be 10");
    }

    function testTransferWorks() public {
        token.rewardComboSet(owner);
        bool ok = token.transfer(bob, 10);

        Assert.ok(ok, "Transfer should return true");
        Assert.equal(token.balanceOf(bob), 10, "Bob should receive 10 coins");
    }

    function testRedeemFreeCoffee() public {
        token.rewardComboSet(owner);
        token.rewardComboSet(owner);
        token.rewardComboSet(owner);
        token.rewardEspresso(owner);

        token.redeemFreeCoffee();
        Assert.equal(token.balanceOf(owner), 0, "Balance should be 0 after redeem");
    }

    function testRedeemWithoutEnoughPointsShouldFail() public {
        try token.redeemFreeCoffee() {
            Assert.ok(false, "Redeem should fail");
        } catch {
            Assert.ok(true, "Redeem failed as expected");
        }
    }

    function testDailyLimitShouldFail() public {
        token.rewardComboSet(owner);
        token.rewardComboSet(owner);
        token.rewardComboSet(owner);
        token.rewardComboSet(owner);
        token.rewardComboSet(owner);

        try token.rewardEspresso(owner) {
            Assert.ok(false, "Daily limit should fail");
        } catch {
            Assert.ok(true, "Daily limit failed as expected");
        }
    }

    function testChangeOwner() public {
        token.changeOwner(alice);
        Assert.equal(token.owner(), alice, "Owner should change to Alice");
    }
}
