// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {BaseScript} from "../utils/Base.s.sol";
import {ZKMVerifierGateway} from "../../src/ZKMVerifierGateway.sol";

/// @notice Deploys the verifier gateway that the Groth16 and Plonk verifiers (from v2.1.0 on) are
/// all added to. The gateway routes each proof by its first 4 bytes, which differ between them.
contract ZKMVerifierGatewayScript is BaseScript {
    string internal constant KEY = "ZKM_VERIFIER_GATEWAY";

    function run() external multichain(KEY) broadcaster {
        // Read config
        bytes32 CREATE2_SALT = readBytes32("CREATE2_SALT");
        address OWNER = readAddress("OWNER");

        // Deploy contract
        address gateway = address(new ZKMVerifierGateway{salt: CREATE2_SALT}(OWNER));

        // Write address
        writeAddress(KEY, gateway);
    }
}
