  // SPDX-License-Identifier: MIT
  pragma solidity ^0.8.26;

  import {Script} from "forge-std/Script.sol";
  import {BasedCertificate} from "../src/BasedCertificate.sol";

  contract Deployment is Script {
      function run() external returns (BasedCertificate) {
          vm.startBroadcast();
          BasedCertificate basedCertificate = new BasedCertificate();
          vm.stopBroadcast();
          return basedCertificate;
      }
  }
