// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

interface ICoffeePoints {
    event PointsEarned(address indexed user, uint256 points, uint256 dayKey);
    event PointsTransferred(address indexed from, address indexed to, uint256 amount);
    event RewardRedeemed(address indexed user, uint256 cost, string reward);

    function name() external view returns (string memory);
    function symbol() external view returns (string memory);
    function totalSupply() external view returns (uint256);

    function balanceOf(address user) external view returns (uint256);

    function rewardEspresso(address user) external;
    function rewardLatte(address user) external;
    function rewardDessert(address user) external;
    function rewardComboSet(address user) external;

    function transfer(address to, uint256 amount) external returns (bool);

    function redeemFreeCoffee() external;
    function redeemFreeDessert() external;
}
