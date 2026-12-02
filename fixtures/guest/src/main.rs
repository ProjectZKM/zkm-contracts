//! Reads `n` and commits `n` and the (n-1)th and nth Fibonacci numbers modulo 7919.
#![no_std]
#![no_main]
zkm_zkvm::entrypoint!(main);

pub fn main() {
    let n = zkm_zkvm::io::read::<u32>();
    zkm_zkvm::io::commit(&n);

    let (mut a, mut b) = (0u32, 1u32);
    for _ in 0..n {
        let c = (a + b) % 7919;
        a = b;
        b = c;
    }

    zkm_zkvm::io::commit(&a);
    zkm_zkvm::io::commit(&b);
}
