// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import "./ICoffeepoint.sol";

contract CoffeePoints is ICoffeePoints {
    string public constant override name = "Coffee Shop Coin";
    string public constant override symbol = "CSC";

    uint256 public override totalSupply;

    uint256 public constant POINTS_ESPRESSO = 10;
    uint256 public constant POINTS_LATTE = 15;
    uint256 public constant POINTS_DESSERT = 15;
    uint256 public constant POINTS_COMBO = 30;

    uint256 public constant MAX_POINTS_PER_DAY = 150;

    uint256 public constant REDEEM_COFFEE_COST = 100;
    uint256 public constant REDEEM_DESSERT_COST = 150;

    address public owner;

    mapping(address => uint256) public override balanceOf;
    mapping(address => mapping(uint256 => uint256)) public earnedPerDay;

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function changeOwner(address newOwner) external onlyOwner {
        require(newOwner != address(0), "Invalid new owner");
        owner = newOwner;
    }

    function rewardEspresso(address user) external onlyOwner {
        _earn(user, POINTS_ESPRESSO);
    }

    function rewardLatte(address user) external onlyOwner {
        _earn(user, POINTS_LATTE);
    }

    function rewardDessert(address user) external onlyOwner {
        _earn(user, POINTS_DESSERT);
    }

    function rewardComboSet(address user) external onlyOwner {
        _earn(user, POINTS_COMBO);
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        require(to != address(0), "Invalid to");
        require(amount > 0, "Amount must be > 0");
        require(balanceOf[msg.sender] >= amount, "Not enough balance");

        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;

        emit PointsTransferred(msg.sender, to, amount);
        return true;
    }

    function redeemFreeCoffee() external {
        _redeem(REDEEM_COFFEE_COST, "Free Coffee");
    }

    function redeemFreeDessert() external {
        _redeem(REDEEM_DESSERT_COST, "Free Dessert");
    }

    function _earn(address user, uint256 points) internal {
        require(user != address(0), "Invalid user");

        uint256 dayKey = block.timestamp / 1 days;

        require(
            earnedPerDay[user][dayKey] + points <= MAX_POINTS_PER_DAY,
            "Daily limit reached"
        );

        earnedPerDay[user][dayKey] += points;

        balanceOf[user] += points;
        totalSupply += points; // mint new Coffee Shop Coins

        emit PointsEarned(user, points, dayKey);
    }

    function _redeem(uint256 cost, string memory reward) internal {
        require(balanceOf[msg.sender] >= cost, "Not enough balance");

        balanceOf[msg.sender] -= cost;
        totalSupply -= cost; // burn coins when redeemed

        emit RewardRedeemed(msg.sender, cost, reward);
    }
}
