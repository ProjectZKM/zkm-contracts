# Ziren Contracts

This repository contains the smart contracts for verifying [Ziren](https://github.com/ProjectZKM/Ziren) EVM proofs.

## Overview
- [`ZKMVerifierGateway`](./src/ZKMVerifierGateway.sol): Routes each proof to the verifier for its version and proof system, by the first 4 bytes of the proof.
- [`IZKMVerifierGateway`](./src/IZKMVerifierGateway.sol): Interface for ZKMVerifierGateway.
- [`IZKMVerifier`](./src/IZKMVerifier.sol): Interface for the verifiers and the gateway.
- [`ZKMMockVerifier`](./src/ZKMMockVerifier.sol): A mock contract for testing Ziren EVM proofs.
- `src/<version>/ZKMVerifierGroth16.sol`, `src/<version>/ZKMVerifierPlonk.sol` (e.g. [`v2.1.0`](./src/v2.1.0)): The verifiers for each Ziren version, which check the proof's verifier selector and pass the program vkey, the public values digest and the VK root to the underlying verifier.
- `src/<version>/Groth16Verifier.sol`, `src/<version>/PlonkVerifier.sol`: Core logic for verifying Groth16 and Plonk EVM proofs, generated from the Ziren circuits.
