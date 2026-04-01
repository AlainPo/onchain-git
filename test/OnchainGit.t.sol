// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../src/OnchainVotingV1.sol";
import "../src/OnchainVotingV2.sol";
import "../src/SimpleProxy.sol";

contract OnchainGitTest is Test {
    OnchainVotingV1 proxyAsV1;
    OnchainVotingV1 v1;
    OnchainVotingV2 v2;
    SimpleProxy proxy;

    address owner = address(0x111);

    function setUp() public {
        vm.startPrank(owner);
        v1 = new OnchainVotingV1();
        // Создаем прокси и сразу ставим реализацию v1
        proxy = new SimpleProxy(address(v1));
        proxyAsV1 = OnchainVotingV1(address(proxy));
        
        // Инициализируем прокси (через delegatecall)
        proxyAsV1.initialize(owner);
        
        // Добавляем V1 в историю
        proxyAsV1.recordNewVersion(address(v1));
        vm.stopPrank();
    }

    function testUpgradeAndRollback() public {
        // 1. Тест V1
        vm.prank(address(0x222));
        proxyAsV1.vote(100);
        assertEq(proxyAsV1.getVotes(100), 1);

        // 2. Апгрейд до V2
        vm.startPrank(owner);
        v2 = new OnchainVotingV2();
        
        proxyAsV1.recordNewVersion(address(v2)); // Пишем в историю (storage)
        proxy.upgrade(address(v2));              // Меняем адрес в прокси
        vm.stopPrank();

        // 3. Тест V2 (голос = 2)
        vm.prank(address(0x333));
        proxyAsV1.vote(100);
        assertEq(proxyAsV1.getVotes(100), 3); // 1 + 2

        // 4. Откат (Rollback)
        vm.startPrank(owner);
        proxyAsV1.rollbackTo(0); // Меняем индекс в storage
        
        // Получаем адрес V1 из истории и физически переключаем прокси
        address oldImpl = proxyAsV1.getVersionHistory()[0];
        proxy.upgrade(oldImpl); 
        vm.stopPrank();

        // 5. Финальная проверка: снова логика V1
        vm.prank(address(0x444));
        proxyAsV1.vote(100);
        assertEq(proxyAsV1.getVotes(100), 4); // 3 + 1
        assertEq(proxyAsV1.getCurrentVersionIndex(), 0);
    }
}