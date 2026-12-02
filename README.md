# Ziren Contracts

This repository contains the smart contracts for verifying [Ziren](https://github.com/ProjectZKM/Ziren) EVM proofs.

## Installation

To install the latest release version:

```bash
forge install ProjectZKM/zkm-contracts
```

Add `@zkm-contracts/=lib/zkm-contracts/contracts/src/` in `remappings.txt`.

### Usage

Once installed, you can import the `IZKMVerifierGateway` interface and use it in your contract:

```solidity
pragma solidity ^0.8.20;

import {IZKMVerifierGateway} from "@zkm-contracts/IZKMVerifierGateway.sol";

contract MyContract {
    address public constant ZKM_VERIFIER_GATEWAY = 0xF43494aaBF009DA5b92Cc7Ef45530377d099b5ED;

    bytes32 public constant PROGRAM_VKEY = ...;

    function myFunction(..., bytes calldata publicValues, bytes calldata proofBytes) external {
        IZKMVerifierGateway(ZKM_VERIFIER_GATEWAY).verifyProof(PROGRAM_VKEY, publicValues, proofBytes);
    }
}
```

The gateway reads the verifier selector from the first 4 bytes of `proofBytes` and routes the proof to the verifier for that version and proof system, so the same address accepts both Groth16 and Plonk proofs and keeps working as new verifier versions are added. You can find the `ZKM_VERIFIER_GATEWAY` address for your chain in the [deployments](./contracts/deployments) directory (the address above is the one on Sepolia).

You can obtain the correct `PROGRAM_VKEY` for your program calling the `setup` function for your ELF:

```rs
    let client = ProverClient::new();
    let (_, vk) = client.setup(ELF);
    println!("PROGRAM_VKEY = {}", vk.bytes32());
```

### Test

```
cd contracts
forge test
```

### Deployments

To deploy the contracts, ensure your [.env](./contracts/.env.example) file is configured with all the chains you want to deploy to. Run the commands below from the `contracts` directory.

Then you can use the `forge script` command to deploy the Ziren Verifier Gateway, which routes both Groth16 and Plonk proofs:

```bash
FOUNDRY_PROFILE=deploy forge script ./script/deploy/ZKMVerifierGateway.s.sol:ZKMVerifierGatewayScript --private-key $PRIVATE_KEY --verify --verifier etherscan --multi --broadcast
```

The `ZKMVerifierGatewayGroth16.s.sol` and `ZKMVerifierGatewayPlonk.s.sol` scripts deploy the per-proof-system gateways that the `v1.0.0` and `v1.1.0` verifiers use.

> [!WARNING]
> Since Glamsterdam, contract creation costs much more gas. Foundry versions that predate it (e.g. 1.7.1) simulate with the old gas costs, so `forge script --broadcast` sets gas limits that are too low and the deployments run out of gas. Use a Foundry version that supports the chain's current hardfork, or run the script without `--broadcast` and send its transactions (in `broadcast/<script>/<chain id>/dry-run/run-latest.json`) with `cast send --gas-limit`, taking the limit from `cast estimate`, which the node computes with the current gas costs.
>
> A transaction can use at most 16,777,216 gas. On Sepolia the `v2.1.0` Plonk verifier took 15,458,194 gas to deploy and the Groth16 verifier 10,050,495.

### Adding Verifiers

You can use the `forge script` command to specify which verifier you want to deploy. For example to deploy the Plonk verifier you can run:

```bash
FOUNDRY_PROFILE=deploy forge script ./script/deploy/v2.1.0/ZKMVerifierPlonk.s.sol:ZKMVerifierScript --private-key $PRIVATE_KEY --verify --verifier etherscan --multi --broadcast
```

or to deploy the Groth16 verifier you can run:

```bash
FOUNDRY_PROFILE=deploy forge script ./script/deploy/v2.1.0/ZKMVerifierGroth16.s.sol:ZKMVerifierScript --private-key $PRIVATE_KEY --verify --verifier etherscan --multi --broadcast
```

Change `v2.1.0` to the desired version to add.

By default (`REGISTER_ROUTE=false`) the script only deploys the verifier and writes its address to the deployments file; the gateway owner then adds it with `addRoute(verifier)`, e.g. in a separate multisig transaction. If the deployer owns the gateway, set `REGISTER_ROUTE=true` to deploy the verifier and add it to `ZKM_VERIFIER_GATEWAY` in one run:

```bash
REGISTER_ROUTE=true FOUNDRY_PROFILE=deploy forge script ./script/deploy/v2.1.0/ZKMVerifierPlonk.s.sol:ZKMVerifierScript --private-key $PRIVATE_KEY --verify --verifier etherscan --multi --broadcast
```

### Freezing Verifiers

> [!WARNING]
> **BE CAREFUL** when freezing a verifier. Once it is frozen, it cannot be unfrozen, and it can no longer be routed to.

To freeze a verifier on the gateway, run:

```bash
FOUNDRY_PROFILE=deploy forge script ./script/deploy/v2.1.0/ZKMVerifierPlonk.s.sol:ZKMVerifierScript --private-key $PRIVATE_KEY --multi --broadcast --sig "freeze()"
```

Change `v2.1.0` to the desired version to freeze. The scripts for `v1.0.0` and `v1.1.0` freeze the route on the gateway for the verifier's proof system (`ZKM_VERIFIER_GATEWAY_GROTH16` or `ZKM_VERIFIER_GATEWAY_PLONK`); to freeze a route on `ZKM_VERIFIER_GATEWAY`, the owner calls `freezeRoute(selector)` on it, where `selector` is the first 4 bytes of the verifier's `VERIFIER_HASH()`.

## For Developers: Integrate ZKM Contracts

This repository contains the EVM contracts for verifying Ziren Groth16 and Plonk EVM proofs.

You can find more details on the contracts in the [`contracts`](./contracts/README.md) directory.

Note: you should ensure that all the contracts are on Solidity version `0.8.20`.

## For Contributors

To update the Ziren contracts, please refer to the [`update`](./UPDATE_CONTRACTS.md) file.

## Acknowledgements
Ziren Contracts draw inspiration from the following projects.
- [sp1-contracts](https://github.com/succinctlabs/sp1-contracts): the verifier gateway, the deploy scripts and the repository layout originate from sp1-contracts.
- [gnark](https://github.com/Consensys/gnark): the Plonk verifier is generated by gnark, and the Groth16 verifier is based on the verifier template by Remco Bloemen that gnark exports.
