// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {Election} from "../src/Election.sol";

contract Deploy is Script {
  function run() external {
    uint256 pk = vm.envUint("PRIVATE_KEY");
    vm.startBroadcast(pk);
    new Election();
    vm.stopBroadcast();
  }
}
