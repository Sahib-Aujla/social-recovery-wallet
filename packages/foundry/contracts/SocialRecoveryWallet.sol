//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

// Good luck!

contract SocialRecoveryWallet is AccessControl {
    error SocialRecoveryWallet__OnlyOwnerCanCall();
    error SocialRecoveryWallet__TransactionFailed();
    error SocialRecoveryWallet__InvalidAddress();
    error SocialRecoveryWallet__RoleAlreadyGranted();
    error SocialRecoveryWallet__AlreadyVoted(address);
    error SocialRecoveryWallet__NotAGuardian();

    // State variables
    address public s_owner;
    bytes32 private constant GUARDIAN = keccak256("GUARDIAN");
    uint256 s_totalVotes;
    uint256 s_votes;
    address[] s_signaled;

    // Events
    event NewOwnerSignaled(
        address indexed guardian,
        address indexed proposedOwner
    );
    event RecoveryExecuted(address indexed newOwner);

    constructor(address[] memory _guardians) {
        s_owner = msg.sender;
        _grantRole(GUARDIAN, msg.sender);
        uint len = _guardians.length;
        for (uint i = 0; i < len; i++) {
            _grantRole(GUARDIAN, _guardians[i]);
        }
        s_totalVotes = len;
    }

    modifier onlyOwner() {
        if (msg.sender != s_owner) {
            revert SocialRecoveryWallet__OnlyOwnerCanCall();
        }
        _;
    }

    function call(
        address target,
        uint256 value,
        bytes memory data
    ) external payable onlyOwner {
        (bool success, ) = target.call{value: value}(data);
        if (!success) {
            revert SocialRecoveryWallet__TransactionFailed();
        }
    }

    function signalNewOwner(address newOwner) external onlyRole(GUARDIAN) {
        uint len = s_signaled.length;
        for (uint i = 0; i < len; i++) {
            if (msg.sender == s_signaled[i]) {
                revert SocialRecoveryWallet__AlreadyVoted(msg.sender);
            }
        }
        s_signaled.push(msg.sender);
        s_votes++;
        if(s_votes==s_totalVotes){
            s_owner=newOwner;
            s_votes=0;
            delete s_signaled;
            _revokeRole(GUARDIAN,newOwner);
        }
    }

    function addGuardian(address guardian) external onlyOwner {
        if (!_grantRole(GUARDIAN, guardian)) {
            revert SocialRecoveryWallet__RoleAlreadyGranted();
        }
        s_totalVotes++;
    }

    function removeGuardian(address guardian) external onlyOwner {
        if (!_revokeRole(GUARDIAN, guardian)) {
            revert SocialRecoveryWallet__NotAGuardian();
        }
        s_totalVotes--;
    }

    function owner()external view returns(address){
        return s_owner;
    }

    function isGuardian(address add)external view returns(bool){
        return hasRole(GUARDIAN,add);
    }

    receive() external payable {}

    fallback() external payable {}
}
