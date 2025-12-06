// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

//--------------------------------------------------------------------------------
// Mok token contract 
contract CVGToken is ERC20, Ownable {
    address public minter;

    constructor() ERC20("Convergence Token", "CVG") Ownable(msg.sender) {}

    modifier onlyMinter() {
        require(msg.sender == minter, "CVGToken: caller is not the minter");
        _;
    }

    function setMinter(address _minter) external onlyOwner {
        minter = _minter;
    }

    function mint(address to, uint256 amount) external onlyMinter {
        _mint(to, amount);
    }
}

//--------------------------------------------------------------------------------
// Mock staking contract 
interface IStakingPositionService {
    function claimCvgCvxMultiple(uint256 tokenId, address user) external returns (uint256);
}

contract StakingPositionService is IStakingPositionService {
    struct Position {
        address owner;
        uint256 lastUpdateTime;
    }

    mapping(uint256 => Position) public positions;
    
    uint256 public constant REWARD_RATE = 1 * 10**18; 

    function stake(uint256 tokenId) external {
        positions[tokenId] = Position({
            owner: msg.sender,
            lastUpdateTime: block.timestamp
        });
    }

    function unstake(uint256 tokenId) external {
        require(positions[tokenId].owner == msg.sender, "Not token owner");
        delete positions[tokenId];
    }

    function claimCvgCvxMultiple(uint256 tokenId, address user) external override returns (uint256) {
        Position storage pos = positions[tokenId];

        if (pos.owner != user) {
            return 0;
        }

        uint256 timeElapsed = block.timestamp - pos.lastUpdateTime;
        
        if (timeElapsed == 0) {
            return 0;
        }

        uint256 reward = timeElapsed * REWARD_RATE;

        pos.lastUpdateTime = block.timestamp;

        return reward;
    }
}

//--------------------------------------------------------------------------------
// Reward distributor 
contract CvxRewardDistributor {
    CVGToken public cvgToken;
    
    mapping(address => bool) public isStakingContract;

    address public treasuryDao;
    address public podRewards;
    uint256 public buffer;

    constructor(address _cvgToken) {
        cvgToken = CVGToken(_cvgToken);
        treasuryDao = msg.sender;
    }

    function toggleStakingContract(address _stakingContract, bool _status) external {
        require(msg.sender == treasuryDao, "!auth");
        isStakingContract[_stakingContract] = _status;
    }

    function claimCvgRewards(uint256 tokenId, address stakingContract) external {
        require(isStakingContract[stakingContract], "Invalid staking contract");

        uint256 amount = IStakingPositionService(stakingContract).claimCvgCvxMultiple(tokenId, msg.sender);
        if (amount > 0) {
            cvgToken.mint(msg.sender, amount);
        }
    }

    function claimMultipleStaking(
        uint256[] calldata tokenIds, 
        address[] calldata claimContracts
    ) external {
        require(tokenIds.length == claimContracts.length, "Length mismatch");

        uint256 totalCvgClaimable = 0;

        for (uint256 i = 0; i < claimContracts.length; i++) {          
            uint256 amount = IStakingPositionService(claimContracts[i])
                .claimCvgCvxMultiple(tokenIds[i], msg.sender);
            
            totalCvgClaimable += amount;
        }

        if (totalCvgClaimable > 0) {
            cvgToken.mint(msg.sender, totalCvgClaimable);
        }
    }

    function setTreasuryDao(address _treasuryDao) external {
        require(msg.sender == treasuryDao, "!auth");
        treasuryDao = _treasuryDao;
    }
    
     function setPodRewards(address _podRewards) external {
        require(msg.sender == treasuryDao, "!auth");
        podRewards = _podRewards;
    }

    function setBuffer(uint256 _buffer) external {
        require(msg.sender == treasuryDao, "!auth");
        buffer = _buffer;
    }

    function getCurrentCycle() external view returns (uint256) {
        return block.number / 1000;
    }

    function getRewardsForCycle(uint256 cycle) external pure returns (uint256) {
        return cycle * 100;
    }
}