# Add a new Ziren Version to `zkm-contracts`

This section outlines the steps required to update the Ziren contracts repository with a new Ziren version. Follow these instructions to ensure the ZKM contracts are correctly updated and aligned with the latest version.

## Add ZKM Verifier Contracts

Let's add the verifier contracts for a new `zkm-sdk` tag.

1. Change the version tag in `Cargo.toml` to the target `Ziren` version (or pin a `rev` until that tag exists).

```toml
[dependencies]
zkm-sdk = { git = "https://github.com/ProjectZKM/Ziren", tag = "<ZKM_TAG>" }
```

2. Update `contracts/src` with the new verifier contracts.

```bash
cargo update

cargo run --bin artifacts --release
```

This will download the circuit artifacts for the Ziren version, write the verifier contracts to `contracts/src/{ZKM_CIRCUIT_VERSION}`, and create the deploy scripts in `contracts/script/deploy/{ZKM_CIRCUIT_VERSION}` from those of `v2.1.0`.

## Add Tests for the New Verifier Contracts

The tests in `contracts/test/{ZKM_CIRCUIT_VERSION}/` verify real Groth16 and Plonk proofs, which
are read from `contracts/test/{ZKM_CIRCUIT_VERSION}/fixtures/{groth16,plonk}-fixture.json`.
The [`fixtures`](./fixtures) workspace generates them.

1. Point the Ziren dependencies in [`fixtures/Cargo.toml`](./fixtures/Cargo.toml) at the Ziren
   version whose circuits produced the new contracts (a tag, or a `rev` on `main` until that tag
   exists), and copy that commit's `rust-toolchain.toml` to `fixtures/`.

2. Generate the fixtures:

```bash
cd fixtures
cargo run --release            # Groth16 and Plonk
cargo run --release -- plonk   # or only one of them
```

This builds the guest program in `fixtures/guest` (the Ziren toolchain must be installed),
proves it, verifies the proof, and writes
`contracts/test/{ZKM_CIRCUIT_VERSION}/fixtures/<system>-fixture.json` with the program `vkey`, the
`publicValues` and the `proof` bytes, as `verifyProof` takes them. Proving downloads the circuit
artifacts to `~/.zkm/circuits` the first time. Without a GPU this takes a while: on a 16-core CPU
each of the two proofs took about 35 minutes.

3. Copy the tests of the previous version (the Groth16 and Plonk verifier tests and the gateway
   test) to `contracts/test/{ZKM_CIRCUIT_VERSION}/`, change the imports and fixture paths to the
   new version, and run them:

```bash
cd contracts
forge test
```

## Create a new release

For users to use the contracts associated with a specific `zkm-sdk` tag, we need to create a new release.

1. Open a PR to add the changes to `main`.
2. After merging to `main`, create a release tag with the same version as the Ziren version used (e.g. `v2.1.0`). For release candidates (e.g. `v2.1.0-rc.1`), the release tag should be a **pre-release** tag.
3. Now users will be able to install contracts for this version with `forge install ProjectZKM/zkm-contracts@VERSION`. By default, `forge install` will install the latest release.

## Appendix

The Ziren Solidity contract artifacts are included in each release of `Ziren`. You can see how these are included in the `Ziren` repository [here](https://github.com/ProjectZKM/Ziren/blob/a87a909ff9a960abd1e115ae877fb779bdecefdd/crates/recursion/gnark-ffi/src/plonk_bn254.rs#L80-L96).
