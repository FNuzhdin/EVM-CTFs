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
    function stake(uint256 tokenId) external;

    function unstake(uint256 tokenId) external;

    function claimCvgCvxMultiple(
        uint256 tokenId,
        address user
    ) external returns (uint256);
}

contract StakingPositionService is IStakingPositionService {
    struct Position {
        address owner;
        uint256 lastUpdateTime;
    }

    mapping(uint256 => Position) public positions;
    uint256 public constant REWARD_RATE = 1 * 10 ** 18;

    function stake(uint256 tokenId) external {
        positions[tokenId] = Position(msg.sender, block.timestamp);
    }

    function unstake(uint256 tokenId) external {
        require(positions[tokenId].owner == msg.sender, "Not token owner");
        delete positions[tokenId];
    }

    function claimCvgCvxMultiple(
        uint256 tokenId,
        address user
    ) external override returns (uint256) {
        Position storage pos = positions[tokenId];
        if (pos.owner != user) return 0;
        uint256 timeElapsed = block.timestamp - pos.lastUpdateTime;
        if (timeElapsed == 0) return 0;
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
    mapping(address => uint256) public totalUserClaims;
    mapping(address => uint256) public lastClaimTimestamp;
    address public treasuryDao;
    address public podRewards;
    address public emergencyManager;
    uint256 public buffer;
    uint256 public claimCooldown;
    uint256 public maxBatchSize;
    bool public claimsEnabled;
    uint256 public totalDistributed;

    event RewardClaimed(
        address indexed user,
        uint256 amount,
        address indexed stakingContract
    );
    event StakingContractUpdated(address indexed contractAddr, bool status);
    event EmergencyPause(bool paused);
    event BufferAdjusted(uint256 newBuffer);

    constructor(address _cvgToken) {
        cvgToken = CVGToken(_cvgToken);
        treasuryDao = msg.sender;
        emergencyManager = msg.sender;
        claimCooldown = 3600;
        maxBatchSize = 50;
        claimsEnabled = true;
        buffer = 1000;
    }

    modifier onlyTreasury() {
        require(msg.sender == treasuryDao, "!treasury");
        _;
    }

    modifier onlyEmergency() {
        require(msg.sender == emergencyManager, "!emergency");
        _;
    }

    modifier whenClaimsActive() {
        require(claimsEnabled, "Claims disabled");
        _;
    }

    function toggleStakingContract(
        address _stakingContract,
        bool _status
    ) external onlyTreasury {
        isStakingContract[_stakingContract] = _status;
        emit StakingContractUpdated(_stakingContract, _status);
    }

    function batchUpdateStakingContracts(
        address[] calldata _contracts,
        bool[] calldata _statuses
    ) external onlyTreasury {
        require(_contracts.length == _statuses.length, "Length mismatch");
        for (uint256 i = 0; i < _contracts.length; i++) {
            isStakingContract[_contracts[i]] = _statuses[i];
            emit StakingContractUpdated(_contracts[i], _statuses[i]);
        }
    }

    function claimCvgRewards(
        uint256 tokenId,
        address stakingContract
    ) external whenClaimsActive {
        require(isStakingContract[stakingContract], "Invalid staking contract");
        require(
            block.timestamp >= lastClaimTimestamp[msg.sender] + claimCooldown,
            "Cooldown active"
        );
        uint256 amount = IStakingPositionService(stakingContract)
            .claimCvgCvxMultiple(tokenId, msg.sender);
        if (amount > 0) {
            cvgToken.mint(msg.sender, amount);
            totalUserClaims[msg.sender] += amount;
            lastClaimTimestamp[msg.sender] = block.timestamp;
            totalDistributed += amount;
            emit RewardClaimed(msg.sender, amount, stakingContract);
        }
    }

    function claimMultipleStaking(
        uint256[] calldata tokenIds,
        address[] calldata claimContracts
    ) external whenClaimsActive {
        require(tokenIds.length == claimContracts.length, "Length mismatch");
        require(tokenIds.length <= maxBatchSize, "Batch too large");
        uint256 totalCvgClaimable = 0;
        for (uint256 i = 0; i < claimContracts.length; i++) {
            uint256 amount = IStakingPositionService(claimContracts[i])
                .claimCvgCvxMultiple(tokenIds[i], msg.sender);
            totalCvgClaimable += amount;
        }
        if (totalCvgClaimable > 0) {
            cvgToken.mint(msg.sender, totalCvgClaimable);
            totalUserClaims[msg.sender] += totalCvgClaimable;
            lastClaimTimestamp[msg.sender] = block.timestamp;
            totalDistributed += totalCvgClaimable;
            emit RewardClaimed(msg.sender, totalCvgClaimable, address(0));
        }
    }

    function getClaimStatistics(
        address user
    )
        external
        view
        returns (uint256 totalClaimed, uint256 lastClaim, uint256 eligibleTime)
    {
        totalClaimed = totalUserClaims[user];
        lastClaim = lastClaimTimestamp[user];
        eligibleTime = lastClaim + claimCooldown;
    }

    function adjustClaimCooldown(uint256 newCooldown) external onlyTreasury {
        require(newCooldown <= 86400, "Cooldown too long");
        claimCooldown = newCooldown;
    }

    function adjustMaxBatchSize(uint256 newMax) external onlyTreasury {
        require(newMax <= 100, "Batch size too large");
        maxBatchSize = newMax;
    }

    function toggleClaims(bool enabled) external onlyEmergency {
        claimsEnabled = enabled;
        emit EmergencyPause(!enabled);
    }

    function setEmergencyManager(address newManager) external onlyTreasury {
        require(newManager != address(0), "Invalid address");
        emergencyManager = newManager;
    }

    function setTreasuryDao(address _treasuryDao) external onlyTreasury {
        require(_treasuryDao != address(0), "Invalid address");
        treasuryDao = _treasuryDao;
    }

    function setPodRewards(address _podRewards) external onlyTreasury {
        podRewards = _podRewards;
    }

    function setBuffer(uint256 _buffer) external onlyTreasury {
        buffer = _buffer;
        emit BufferAdjusted(_buffer);
    }
}
