// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../src/OnchainVotingV1.sol";
import "../src/SimpleProxy.sol";

contract DeployOnchainGit is Script {
    function run() external {
        // Получаем приватный ключ из .env или используем стандартный для локалхоста
        uint256 deployerPrivateKey = vm.envOr("PRIVATE_KEY", uint256(0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80));
        address deployerAddress = vm.addr(deployerPrivateKey);

        vm.startBroadcast(deployerPrivateKey);

        // 1. Деплоим логику V1
        OnchainVotingV1 v1 = new OnchainVotingV1();
        console.log("Implementation V1 deployed at:", address(v1));

        // 2. Деплоим прокси и связываем его с V1
        SimpleProxy proxy = new SimpleProxy(address(v1));
        console.log("Proxy (Entry Point) deployed at:", address(proxy));

        // 3. Инициализируем прокси через интерфейс V1
        OnchainVotingV1 proxyAsV1 = OnchainVotingV1(address(proxy));
        proxyAsV1.initialize(deployerAddress);
        
        // 4. Записываем первую версию в Onchain Git историю
        proxyAsV1.recordNewVersion(address(v1));
        
        console.log("System initialized with owner:", deployerAddress);
        console.log("Current version index:", proxyAsV1.getCurrentVersionIndex());

        vm.stopBroadcast();
    }
}