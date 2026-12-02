// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {ZKMVerifierGateway} from "../../src/ZKMVerifierGateway.sol";
import {IZKMVerifierGatewayErrors} from "../../src/IZKMVerifierGateway.sol";
import {ZKMVerifier as ZKMVerifierGroth16} from "../../src/v2.1.0/ZKMVerifierGroth16.sol";
import {ZKMVerifier as ZKMVerifierPlonk} from "../../src/v2.1.0/ZKMVerifierPlonk.sol";

/// @notice One gateway serves the Groth16 and the Plonk verifier: each proof is routed by the
/// selector in its first 4 bytes. The fixtures are the ones the verifier tests use.
contract ZKMVerifierGatewayV2_1_0Test is Test {
    struct Fixture {
        bytes32 programVKey;
        bytes publicValues;
        bytes proof;
    }

    Fixture internal groth16;
    Fixture internal plonk;

    address internal owner;
    address internal groth16Verifier;
    address internal plonkVerifier;
    ZKMVerifierGateway internal gateway;

    function setUp() public {
        groth16 = readFixture("/test/v2.1.0/fixtures/groth16-fixture.json");
        plonk = readFixture("/test/v2.1.0/fixtures/plonk-fixture.json");

        owner = makeAddr("owner");
        groth16Verifier = address(new ZKMVerifierGroth16());
        plonkVerifier = address(new ZKMVerifierPlonk());
        gateway = new ZKMVerifierGateway(owner);

        vm.startPrank(owner);
        gateway.addRoute(groth16Verifier);
        gateway.addRoute(plonkVerifier);
        vm.stopPrank();
    }

    function readFixture(string memory file) internal view returns (Fixture memory) {
        string memory json = vm.readFile(string.concat(vm.projectRoot(), file));
        return Fixture({
            programVKey: vm.parseJsonBytes32(json, ".vkey"),
            publicValues: vm.parseJsonBytes(json, ".publicValues"),
            proof: vm.parseJsonBytes(json, ".proof")
        });
    }

    function test_Routes() public view {
        (address verifier, bool frozen) =
            gateway.routes(bytes4(ZKMVerifierGroth16(groth16Verifier).VERIFIER_HASH()));
        assertEq(verifier, groth16Verifier);
        assertFalse(frozen);

        (verifier, frozen) = gateway.routes(bytes4(ZKMVerifierPlonk(plonkVerifier).VERIFIER_HASH()));
        assertEq(verifier, plonkVerifier);
        assertFalse(frozen);
    }

    function test_VerifyProof_Groth16() public view {
        gateway.verifyProof(groth16.programVKey, groth16.publicValues, groth16.proof);
    }

    function test_VerifyProof_Plonk() public view {
        gateway.verifyProof(plonk.programVKey, plonk.publicValues, plonk.proof);
    }

    /// @notice Freezing one proof system's route leaves the other one working.
    function test_FreezeRoute_OnlyAffectsThatProofSystem() public {
        bytes4 groth16Selector = bytes4(ZKMVerifierGroth16(groth16Verifier).VERIFIER_HASH());
        vm.prank(owner);
        gateway.freezeRoute(groth16Selector);

        vm.expectRevert(
            abi.encodeWithSelector(
                IZKMVerifierGatewayErrors.RouteIsFrozen.selector, groth16Selector
            )
        );
        gateway.verifyProof(groth16.programVKey, groth16.publicValues, groth16.proof);

        gateway.verifyProof(plonk.programVKey, plonk.publicValues, plonk.proof);
    }
}
