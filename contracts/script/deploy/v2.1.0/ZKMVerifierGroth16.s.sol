// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {BaseScript} from "../../utils/Base.s.sol";
import {ZKMVerifier} from "../../../src/v2.1.0/ZKMVerifierGroth16.sol";
import {ZKMVerifierGateway} from "../../../src/ZKMVerifierGateway.sol";
import {IZKMVerifierWithHash} from "../../../src/IZKMVerifier.sol";

contract ZKMVerifierScript is BaseScript {
    string internal constant KEY = "V2_1_0_ZKM_VERIFIER_GROTH16";

    function run() external multichain(KEY) broadcaster {
        // Read config
        bytes32 CREATE2_SALT = readBytes32("CREATE2_SALT");

        // Deploy contract
        address verifier = address(new ZKMVerifier{salt: CREATE2_SALT}());

        // Add the verifier to the gateway. Off by default, since only the gateway owner can add a
        // route: set REGISTER_ROUTE=true when the deployer is the owner, otherwise have the owner
        // (e.g. a multisig) call `addRoute(verifier)` afterwards.
        if (vm.envOr("REGISTER_ROUTE", false)) {
            address ZKM_VERIFIER_GATEWAY = readAddress("ZKM_VERIFIER_GATEWAY");
            ZKMVerifierGateway gateway = ZKMVerifierGateway(ZKM_VERIFIER_GATEWAY);
            gateway.addRoute(verifier);
        }

        // Write address
        writeAddress(KEY, verifier);
    }

    function freeze() external multichain(KEY) broadcaster {
        // Read config
        address ZKM_VERIFIER_GATEWAY = readAddress("ZKM_VERIFIER_GATEWAY");
        address ZKM_VERIFIER = readAddress(KEY);

        // Freeze the verifier on the gateway
        ZKMVerifierGateway gateway = ZKMVerifierGateway(ZKM_VERIFIER_GATEWAY);
        bytes4 selector = bytes4(IZKMVerifierWithHash(ZKM_VERIFIER).VERIFIER_HASH());
        gateway.freezeRoute(selector);
    }
}
