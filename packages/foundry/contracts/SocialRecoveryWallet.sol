//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {console2} from "../lib/forge-std/src/console2.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

// Good luck!

contract SocialRecoveryWallet is AccessControl {
    error SocialRecoveryWallet__OnlyOwnerCanCall();
    error SocialRecoveryWallet__TransactionFailed();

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
        if(!success){
            revert SocialRecoveryWallet__TransactionFailed();
        }
    }

    function signalNewOwner(address newOwner) external {}

    function addGuardian(address guardian) external {}

    function removeGuardian(address guardian) external {}

    receive() external payable {}

    fallback() external payable {}
}
