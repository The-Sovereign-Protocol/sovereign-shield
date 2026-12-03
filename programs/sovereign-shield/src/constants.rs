use anchor_lang::prelude::*;

pub const TREE_DEPTH: usize = 20;
pub const ROOT_HISTORY_SIZE: usize = 32;
pub const MAX_PENDING_LEAVES: usize = 64;

/// Official Sovereign Protocol addresses (Solana)
pub const CROWDFUND_TREASURY: &str = "FiS6qMJDStCdmYFA1cAJLyJzyktkknDNLx62sAfNgLLT";
pub const POL_VAULT: &str = "GLjBAeSvehAG2hiWGYfnMR86mqRodJrk73gsV6GQqZeU";

/// Domain-separation tags matching circuits/common/poseidon_ds.circom
pub const DS_S: u8 = 1;
pub const DS_V: u8 = 2;
pub const DS_C: u8 = 3;
pub const DS_N: u8 = 4;
pub const DS_O: u8 = 5;
pub const DS_T: u8 = 6;
pub const DS_M: u8 = 7;

/// Minimum compute unit limit required for Groth16 (alt_bn128) + nullifier init + CPI.
pub const RECOMMENDED_COMPUTE_UNITS: u32 = 450_000;
