//! Proves the guest with Groth16 and/or Plonk and writes one fixture per proof system to
//! `contracts/test/<ZKM_CIRCUIT_VERSION>/fixtures/<system>-fixture.json`:
//!
//! ```json
//! { "vkey": "0x..", "publicValues": "0x..", "proof": "0x.." }
//! ```
//!
//! Usage: `cargo run --release -- [groth16] [plonk]` (both when none is given).
use std::path::PathBuf;

use zkm_sdk::{include_elf, utils, HashableKey, ProverClient, ZKMStdin, ZKM_CIRCUIT_VERSION};

const ELF: &[u8] = include_elf!("fixtures-guest");

/// The input to the guest.
const N: u32 = 20;

fn main() {
    utils::setup_logger();

    let mut systems: Vec<String> = std::env::args().skip(1).collect();
    if systems.is_empty() {
        systems = vec!["groth16".into(), "plonk".into()];
    }

    let out_dir = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
        .join("../../contracts/test")
        .join(ZKM_CIRCUIT_VERSION)
        .join("fixtures");
    std::fs::create_dir_all(&out_dir).expect("failed to create the fixtures directory");

    let client = ProverClient::new();
    let (pk, vk) = client.setup(ELF);
    println!("vkey: {}", vk.bytes32());

    for system in systems {
        let mut stdin = ZKMStdin::new();
        stdin.write(&N);

        let builder = client.prove(&pk, stdin);
        let proof = match system.as_str() {
            "groth16" => builder.groth16().run(),
            "plonk" => builder.plonk().run(),
            other => panic!("unknown proof system `{other}`, expected `groth16` or `plonk`"),
        }
        .expect("proving failed");
        client.verify(&proof, &vk).expect("the proof does not verify");

        let fixture = serde_json::json!({
            "vkey": vk.bytes32(),
            "publicValues": format!("0x{}", hex::encode(proof.public_values.as_slice())),
            "proof": format!("0x{}", hex::encode(proof.bytes().expect("no byte encoding"))),
        });
        let path = out_dir.join(format!("{system}-fixture.json"));
        std::fs::write(&path, serde_json::to_string_pretty(&fixture).unwrap() + "\n")
            .expect("failed to write the fixture");
        println!("wrote {}", path.display());
    }
}
