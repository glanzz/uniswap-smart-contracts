pragma solidity ^0.8.0;

import "@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";

contract DAIETHOracle {
  AggregatorV3Interface public priceETHFeed;
  AggregatorV3Interface public priceDAIFeed;
  uint public slippage = 0.001;

  constructor(address _priceETHFeed, address _priceDAIFeed) {
    priceETHFeed = AggregatorV3Interface(_priceETHFeed);
    priceDAIFeed = AggregatorV3Interface(_priceDAIFeed);
  }

  function _getLatestDAIUSDPrice() private view returns (int256) {
    ( , int256 answer, , , ) = priceDAIFeed.latestRoundData();
    return answer;
  }
  function _getLatestETHUSDPrice() private view returns (int256) {
    ( , int256 answer, , , ) = priceETHFeed.latestRoundData();
    return answer;
  }

  function exchangeRate() private view returns (int256) {
    return _getLatestDAIUSDPrice()/_getLatestETHUSDPrice();
  }
  function estimatedAmount(unit amountIn) public view returns (uint) {
    return amountIn * exchangeRate();
  }
  function getAmountOut(unit amountIn) public view returns (uint) {
    return estimatedAmount() * slippage;
  }
}
