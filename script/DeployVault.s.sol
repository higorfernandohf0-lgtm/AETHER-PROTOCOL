// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {AetherVault} from "../src/vault/AetherVault.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract DeployVault is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        // USDC oficial da Sepolia
        address usdcSepolia = 0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238;

        vm.startBroadcast(deployerPrivateKey);

        // 1. Deploy da implementação
        AetherVault vaultImpl = new AetherVault();
        console.log("Vault Implementation deployed at:", address(vaultImpl));

        // 2. Deploy do proxy (ERC1967) com os dados de inicialização
        bytes memory initData = abi.encodeWithSelector(
            AetherVault.initialize.selector,
            IERC20(usdcSepolia),
            deployer
        );
        ERC1967Proxy proxy = new ERC1967Proxy(address(vaultImpl), initData);
        console.log("Vault Proxy deployed at:", address(proxy));

        vm.stopBroadcast();
    }
}
