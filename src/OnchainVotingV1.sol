// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "./AppStorage.sol";

contract OnchainVotingV1 is Initializable, OwnableUpgradeable {
    using AppStorage for AppStorage.State;

    function initialize(address initialOwner) public initializer {
        __Ownable_init(initialOwner);
        AppStorage.State storage s = AppStorage.layout();
        // Важно: не пушим адрес(this), так как это адрес реализации,
        // а в истории должны быть адреса для апгрейда.
    }

    function recordNewVersion(address newImplementation) external onlyOwner {
        AppStorage.State storage s = AppStorage.layout();
        s.versionHistory.push(newImplementation);
        s.currentVersionIndex = s.versionHistory.length - 1;
    }

    function rollbackTo(uint256 index) external onlyOwner {
        AppStorage.State storage s = AppStorage.layout();
        require(index < s.versionHistory.length, "Invalid index");
        s.currentVersionIndex = index;
        // ВНИМАНИЕ: Здесь НЕ должно быть вызовов upgradeTo! 
        // Логику переключения адреса в прокси сделает сам тест.
    }

    function getVersionHistory() public view returns (address[] memory) {
        return AppStorage.layout().versionHistory;
    }

    function getCurrentVersionIndex() public view returns (uint256) {
        return AppStorage.layout().currentVersionIndex;
    }

    function vote(uint256 proposalId) public virtual {
        AppStorage.State storage s = AppStorage.layout();
        require(!s.hasVoted[msg.sender], "Already voted");
        s.votes[proposalId] += 1;
        s.hasVoted[msg.sender] = true;
    }

    function getVotes(uint256 proposalId) public view returns (uint256) {
        return AppStorage.layout().votes[proposalId];
    }
}