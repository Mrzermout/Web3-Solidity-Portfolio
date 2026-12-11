// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract HardCapCrowdfunding {
    address public owner;
    uint256 public targetAmount; // Minimum goal needed
    uint256 public hardCap;      // Maximum limit allowed
    uint256 public totalRaised;
    
    mapping(address => uint256) public contributions;

    constructor(uint256 _targetAmount, uint256 _hardCap) {
        require(_hardCap >= _targetAmount, "Hard cap must be >= target");
        owner = msg.sender;
        targetAmount = _targetAmount;
        hardCap = _hardCap;
    }

    function contribute() public payable {
        require(msg.value > 0, "Send some ETH!");
        require(totalRaised + msg.value <= hardCap, "Transaction exceeds Hard Cap limit");
        
        contributions[msg.sender] += msg.value;
        totalRaised += msg.value;
    }

    function withdraw() public {
        require(msg.sender == owner, "Not the owner");
        require(totalRaised >= targetAmount, "Target not reached");
        
        (bool success, ) = payable(owner).call{value: address(this).balance}("");
        require(success, "Transfer failed");
    }

    function claimRefund() public {
        require(totalRaised < targetAmount, "Target was reached, no refunds!");
        uint256 amountToRefund = contributions[msg.sender];
        require(amountToRefund > 0, "You did not contribute anything");

        contributions[msg.sender] = 0;
        
        (bool success, ) = payable(msg.sender).call{value: amountToRefund}("");
        require(success, "Refund failed");
    }
}
