// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

//--------------------------------------------------------------------------------
// Mock token contract
contract MockToken is ERC20, Ownable {
    constructor() ERC20("Level Token", "LVL") Ownable(msg.sender) {}

    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }
}

//--------------------------------------------------------------------------------
// Referral Controller
contract LevelReferralController is Ownable, ReentrancyGuard {
    IERC20 public rewardToken;

    struct UserTier {
        uint256 multiplier;
        bool isActive;
    }

    mapping(address => uint256) public userTierLevel;
    mapping(uint256 => UserTier) public tiers;
    
    // Epoch ID => User => Amount
    mapping(uint256 => mapping(address => uint256)) public epochRewards;
    // Epoch ID => User => Claimed Status
    mapping(uint256 => mapping(address => bool)) public isClaimed;

    event Claimed(address indexed user, uint256 amount, uint256 epochId);
    event TierUpdated(address indexed user, uint256 tier);
    event RewardsSet(uint256 epochId, uint256 totalAmount);

    constructor(address _rewardToken) Ownable(msg.sender) {
        rewardToken = IERC20(_rewardToken);
        
        // Setup default tiers
        tiers[0] = UserTier(100, true); // Basic
        tiers[1] = UserTier(120, true); // Silver
        tiers[2] = UserTier(150, true); // Gold
    }

    function setTier(uint256 _tierId, uint256 _multiplier) external onlyOwner {
        tiers[_tierId] = UserTier(_multiplier, true);
    }

    function setUserTier(address _user, uint256 _tierId) external onlyOwner {
        require(tiers[_tierId].isActive, "Invalid tier");
        userTierLevel[_user] = _tierId;
        emit TierUpdated(_user, _tierId);
    }

    function setEpochReward(uint256 _epochId, address _user, uint256 _amount) external onlyOwner {
        epochRewards[_epochId][_user] = _amount;
    }

    function getClaimableReward(address _user, uint256 _epochId) public view returns (uint256) {
        if (isClaimed[_epochId][_user]) {
            return 0;
        }
        uint256 baseAmount = epochRewards[_epochId][_user];
        uint256 tierId = userTierLevel[_user];
        uint256 multiplier = tiers[tierId].isActive ? tiers[tierId].multiplier : 100;
        
        return (baseAmount * multiplier) / 100;
    }

    function claimMultiple(uint256[] calldata _epochIds) external nonReentrant {
        uint256 totalClaimAmount = 0;
        
        for (uint256 i = 0; i < _epochIds.length; i++) {
            uint256 epochId = _epochIds[i];

            // Check if valid epoch 
            require(epochId > 0, "Invalid Epoch");

            if (!isClaimed[epochId][msg.sender]) {
                uint256 reward = getClaimableReward(msg.sender, epochId);
                
                // Add to total
                if (reward > 0) {
                    totalClaimAmount += reward;
                }
            }
        }

        require(totalClaimAmount > 0, "No claimable rewards");
        require(rewardToken.balanceOf(address(this)) >= totalClaimAmount, "Insufficent protocol funds");

        for (uint256 i = 0; i < _epochIds.length; i++) {
            uint256 epochId = _epochIds[i];
            
            if (!isClaimed[epochId][msg.sender]) {
                isClaimed[epochId][msg.sender] = true;
                emit Claimed(msg.sender, epochRewards[epochId][msg.sender], epochId);
            }
        }

        bool success = rewardToken.transfer(msg.sender, totalClaimAmount);
        require(success, "Transfer failed");
    }
}