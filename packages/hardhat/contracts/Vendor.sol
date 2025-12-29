pragma solidity ^0.8.20; //Do not change the solidity version as it negatively impacts submission grading
// SPDX-License-Identifier: MIT

import "@openzeppelin/contracts/access/Ownable.sol";
import "./YourToken.sol";

contract Vendor is Ownable {
    // event BuyTokens(address buyer, uint256 amountOfETH, uint256 amountOfTokens);

    YourToken public yourToken;

    uint256 public tokensPerEth = 100;

    event BuyTokens(address buyer, uint256 amountOfETH, uint256 amountOfTokens);

    event SellTokens(address seller, uint256 amountOfTokens, uint256 amountOfETH);

    constructor(address tokenAddress) Ownable(msg.sender) {
        yourToken = YourToken(tokenAddress);
    }

    // ToDo: create a payable buyTokens() function:
    function buyTokens() public payable
    {
        uint256 amountOfTokens = msg.value * tokensPerEth;

        yourToken.transfer(msg.sender, amountOfTokens);

        emit BuyTokens(msg.sender, msg.value, amountOfTokens);
    }

    // ToDo: create a withdraw() function that lets the owner withdraw ETH
    function withdraw() public onlyOwner
    {
        (bool success, ) = payable(owner()).call{value: address(this).balance}("");

        require(success, "Failed to send Ether");
    }

    // ToDo: create a sellTokens(uint256 _amount) function:
    function sellTokens(uint256 amount) public
    {
        require(amount > 0, "Amount must be greater than zero");

        uint256 amountOfETH = amount / tokensPerEth;

        require(
            address(this).balance >= amountOfETH,
            "Vendor has not enough ETH"
        );

        bool success = yourToken.transferFrom(
            msg.sender,
            address(this),
            amount
        );
        require(success, "Token transfer failed");

        (bool ethSuccess, ) = payable(msg.sender).call{value: amountOfETH}("");
        require(ethSuccess, "ETH transfer failed");

        emit SellTokens(msg.sender, amount, amountOfETH);
    }
}
