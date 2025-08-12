// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/utils/math/Math.sol";

contract TokenVesting is AccessControl {
    bytes32 public constant VESTING_ADMIN_ROLE = keccak256("VESTING_ADMIN_ROLE");

    struct VestingSchedule {
        uint256 totalAmount;
        uint256 releasedAmount;
        uint64 start;
        uint64 duration;
    }

    mapping(address => VestingSchedule) public vestingSchedules;
    IERC20 public immutable token;
    uint256 public totalVestedAmount;

    constructor(IERC20 _token) {
        token = _token;
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(VESTING_ADMIN_ROLE, msg.sender);
    }

    function createVestingSchedule(
        address beneficiary,
        uint256 totalAmount,
        uint64 start,
        uint64 duration
    ) external onlyRole(VESTING_ADMIN_ROLE) {
        require(vestingSchedules[beneficiary].totalAmount == 0, "Already exists");
        require(start > block.timestamp, "Start time must be in the future");
        require(duration > 0, "Duration must be greater than 0");
        require(totalAmount > 0, "Total amount must be greater than 0");

        vestingSchedules[beneficiary] = VestingSchedule({
            totalAmount: totalAmount,
            releasedAmount: 0,
            start: start,
            duration: duration
        });
        totalVestedAmount += totalAmount;
    }

    function release() external {
        VestingSchedule storage schedule = vestingSchedules[msg.sender];
        require(schedule.totalAmount > 0, "No schedule");
        
        uint256 vested = vestedAmount(schedule);
        uint256 unreleased = vested - schedule.releasedAmount;
        require(unreleased > 0, "Nothing to release");

        schedule.releasedAmount += unreleased;
        totalVestedAmount -= unreleased;
        
        require(token.transfer(msg.sender, unreleased), "Transfer failed");
    }

    function vestedAmount(VestingSchedule memory schedule) public view returns (uint256) {
        if (block.timestamp < schedule.start) {
            return 0;
        } else if (block.timestamp >= schedule.start + schedule.duration) {
            return schedule.totalAmount;
        } else {
            return Math.mulDiv(
                schedule.totalAmount,
                block.timestamp - schedule.start,
                schedule.duration
            );
        }
    }

    function getVestingSchedule(address beneficiary) external view returns (
        uint256 totalAmount,
        uint256 releasedAmount,
        uint64 start,
        uint64 duration
    ) {
        VestingSchedule storage schedule = vestingSchedules[beneficiary];
        return (
            schedule.totalAmount,
            schedule.releasedAmount,
            schedule.start,
            schedule.duration
        );
    }
}