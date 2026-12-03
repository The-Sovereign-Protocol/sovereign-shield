use anchor_lang::prelude::*;
use crate::constants::{MAX_PENDING_LEAVES, ROOT_HISTORY_SIZE, TREE_DEPTH};

#[account]
pub struct ShieldPoolState {
    pub authority: Pubkey,
    pub pol_vault: Pubkey,
    pub mint: Pubkey,
    /// Fixed denomination for v1 (0 for variable-value v2 pools)
    pub fixed_denomination: u64,
    pub next_leaf_index: u32,
    pub current_root_index: u16,
    pub root_history: [[u8; 32]; ROOT_HISTORY_SIZE],
    /// Frontier of filled left subtrees (depth * 32 bytes = 640 bytes for d = 20)
    pub frontier: [[u8; 32]; TREE_DEPTH],
    pub bump: u8,
}

#[account]
pub struct PendingLeafBuffer {
    pub pool: Pubkey,
    pub start_leaf_index: u32,
    pub count: u16,
    pub rolling_hash: [u8; 32],
    pub leaves: [[u8; 32]; MAX_PENDING_LEAVES],
    pub bump: u8,
}

/// Discriminator-only 8-byte account seeded by [b"nullifier", pool.key(), &nullifier_hash].
/// Prevents double-spends atomically via Anchor `init` (~0.00095 SOL permanent rent).
#[account]
pub struct NullifierMarker {}

impl ShieldPoolState {
    pub fn contains_root(&self, root: &[u8; 32]) -> bool {
        self.root_history.iter().any(|r| r == root)
    }
}
