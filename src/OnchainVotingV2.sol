// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./OnchainVotingV1.sol";

contract OnchainVotingV2 is OnchainVotingV1 {
    using AppStorage for AppStorage.State;

    // В V2 каждый голос весит 2 очка
    function vote(uint256 proposalId) public override {
        AppStorage.State storage s = AppStorage.layout();
        require(!s.hasVoted[msg.sender], "Already voted");
        s.votes[proposalId] += 2;
        s.hasVoted[msg.sender] = true;
    }
}