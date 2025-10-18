pragma solidity ^0.6.6;

import './interfaces/ILiquidityValueCalculator.sol';
import '@uniswap/v2-periphery/contracts/libraries/UniswapV2Library.sol';
import '@uniswap/v2-core/contracts/interfaces/IUniswapV2Pair.sol';
import '@uniswap/v2-core/contracts/libraries/UniswapV2Router02.sol';
import './DAIETHOracle.sol';

contract LiquidityValueCalculator is ILiquidityValueCalculator {
    address public factory;
    DAIAggregator private daioracle;
    constructor(address factory_, address aggregatorAddress) public {
        factory = factory_;
        daioracle = DAIAggregator(aggregatorAddress);
    }
    function pairinfo(address tokenA, address tokenB) internal view returns (uint reserveA, uint reserveB, uint totalSupply) {
      IUniswapV2Pair pair = IUniswapV2Pair(UniswapV2Library.pairFor(tokenA, tokenB, factory));
      totalSupply = pair.totalSupply();
      (uint reserves0, uint reserves1, uint blockTimeStampLatest) = pair.getReserves();
      (reserveA, reserveB) = tokenA == pair.token0() ? (reserves0, reserves1) : (reserves1, reserves0);
    }

    function computeLiquidityShareValue(uint liquidity, address tokenA, address tokenB) external override returns (uint tokenAAmount, uint tokenBAmount) {
      (uint reserveA, uint reserveB, uint totalSupply ) = pairinfo(tokenA, tokenB);
      require(totalSupply > 0, "No liquidity in pool");
      (tokenAAmount, tokenBAmount) = ((liquidity * reserveA)/totalSupply, (liquidity * reserveB)/totalSupply);
    }

    function swap50DAI() {
      uint amountIn = 50 * 10 ** DAI.decimals();
      require(DAI.transferFrom(msg.sender, address(this), amountIn), 'transferFrom failed');
      require(DAI.approve(address(UniswapV2Router02), amountIn), 'approve failed');
      address[] memory path = new address[](2);
      path[0] = address(DAI);
      path[1] = UniswapV2Router02.WETH();
      this.daioracle.getAmountOut(amountIn);
      this.swapExactTokensForETH(amountIn, amont);
    }

    
}