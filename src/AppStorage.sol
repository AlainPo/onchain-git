// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

library AppStorage {
    struct State {
        address[] versionHistory;
        uint256 currentVersionIndex;
        mapping(uint256 => uint256) votes;
        mapping(address => bool) hasVoted;
    }

    // ERC-7201: keccak256(abi.encode(uint256(keccak256("onchain.git.storage")) - 1)) & ~bytes32(uint256(0xff))
    bytes32 private constant STORAGE_SLOT = 0x1801297e2686df707831f55a16d510f0190870956900f9185e495201a073e500;

    function layout() internal pure returns (State storage l) {
        bytes32 slot = STORAGE_SLOT;
        assembly {
            l.slot := slot
        }
    }
}