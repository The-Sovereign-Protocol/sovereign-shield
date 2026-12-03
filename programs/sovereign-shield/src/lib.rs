use anchor_lang::prelude::*;

pub mod constants;
pub mod errors;
pub mod state;

use constants::*;
use errors::ShieldError;
use state::*;

declare_id!("Sh1eLd1111111111111111111111111111111111111");

#[program]
pub mod sovereign_shield {
    use super::*;

    pub fn initialize_pool(
        ctx: Context<InitializePool>,
        fixed_denomination: u64,
    ) -> Result<()> {
        let pool = &mut ctx.accounts.pool;
        pool.authority = ctx.accounts.authority.key();
        pool.pol_vault = ctx.accounts.pol_vault.key();
        pool.mint = ctx.accounts.mint.key();
        pool.fixed_denomination = fixed_denomination;
        pool.next_leaf_index = 0;
        pool.current_root_index = 0;
        pool.bump = ctx.bumps.pool;
        Ok(())
    }

    /// Enqueues a genesis deposit commitment.
    /// In Phase 02, computes `leaf = sol_poseidon(DS_C, c_raw, amount, mint, 0, 1, depositor)`
    /// on-chain after transferring `amount` tokens into the Vault PDA.
    pub fn deposit(
        _ctx: Context<Deposit>,
        _raw_commitment: [u8; 32],
        _amount: u64,
    ) -> Result<()> {
        err!(ShieldError::Phase02Pending)
    }

    /// Permissionless batcher advances `ShieldPoolState.frontier` and `root_history`
    /// using an off-chain Groth16 proof over `PendingLeafBuffer.rolling_hash`.
    pub fn batch_insert(
        _ctx: Context<BatchInsert>,
        _proof: [u8; 256],
        _new_root: [u8; 32],
    ) -> Result<()> {
        err!(ShieldError::Phase02Pending)
    }

    /// Standard private withdrawal or shielded CPI bet into Sovereign Predict.
    /// Requires a v0 Versioned Transaction + ALT and >= 450,000 Compute Units.
    pub fn spend_and_cpi(
        _ctx: Context<SpendAndCpi>,
        _proof: [u8; 256],
        _state_root: [u8; 32],
        _asp_root: [u8; 32],
        _nullifier: [u8; 32],
        _change_commit: [u8; 32],
        _ticket_commit: [u8; 32],
        _expiry_slot: u64,
    ) -> Result<()> {
        err!(ShieldError::Phase02Pending)
    }

    /// Version 2 provenance-preserving payout re-entry from Sovereign Predict claim ticket T.
    pub fn redeem_shielded(
        _ctx: Context<RedeemShielded>,
        _proof: [u8; 256],
        _ticket_commit: [u8; 32],
        _payout_value: u64,
        _new_commit: [u8; 32],
        _expiry_slot: u64,
    ) -> Result<()> {
        err!(ShieldError::Phase02Pending)
    }

    /// Permissionless censorship-escape hatch: refunds directly to the original depositor
    /// without any ASP root check.
    pub fn ragequit(
        _ctx: Context<Ragequit>,
        _proof: [u8; 256],
        _state_root: [u8; 32],
        _nullifier: [u8; 32],
        _expiry_slot: u64,
    ) -> Result<()> {
        err!(ShieldError::Phase02Pending)
    }
}

#[derive(Accounts)]
pub struct InitializePool<'info> {
    #[account(
        init,
        payer = authority,
        space = 8 + 32 + 32 + 32 + 8 + 4 + 2 + (32 * ROOT_HISTORY_SIZE) + (32 * TREE_DEPTH) + 1,
        seeds = [b"shield_pool", mint.key().as_ref()],
        bump
    )]
    pub pool: Account<'info, ShieldPoolState>,
    /// CHECK: Sovereign POL vault receiver
    pub pol_vault: UncheckedAccount<'info>,
    /// CHECK: SPL token mint (e.g. USDC) or native SOL wrapper
    pub mint: UncheckedAccount<'info>,
    #[account(mut)]
    pub authority: Signer<'info>,
    pub system_program: Program<'info, System>,
}

#[derive(Accounts)]
pub struct Deposit<'info> {
    #[account(mut)]
    pub pool: Account<'info, ShieldPoolState>,
    #[account(mut)]
    pub pending_buffer: Account<'info, PendingLeafBuffer>,
    #[account(mut)]
    pub depositor: Signer<'info>,
}

#[derive(Accounts)]
pub struct BatchInsert<'info> {
    #[account(mut)]
    pub pool: Account<'info, ShieldPoolState>,
    #[account(mut)]
    pub pending_buffer: Account<'info, PendingLeafBuffer>,
    pub batcher: Signer<'info>,
}

#[derive(Accounts)]
#[instruction(_proof: [u8; 256], _state_root: [u8; 32], _asp_root: [u8; 32], nullifier: [u8; 32])]
pub struct SpendAndCpi<'info> {
    pub pool: Account<'info, ShieldPoolState>,
    #[account(
        init,
        payer = relayer,
        space = 8,
        seeds = [b"nullifier", pool.key().as_ref(), &nullifier],
        bump
    )]
    pub nullifier_marker: Account<'info, NullifierMarker>,
    #[account(mut)]
    pub relayer: Signer<'info>,
    pub system_program: Program<'info, System>,
}

#[derive(Accounts)]
pub struct RedeemShielded<'info> {
    pub pool: Account<'info, ShieldPoolState>,
    #[account(mut)]
    pub pending_buffer: Account<'info, PendingLeafBuffer>,
    pub ticket_owner: Signer<'info>,
    #[account(mut)]
    pub relayer: Signer<'info>,
}

#[derive(Accounts)]
#[instruction(_proof: [u8; 256], _state_root: [u8; 32], nullifier: [u8; 32])]
pub struct Ragequit<'info> {
    pub pool: Account<'info, ShieldPoolState>,
    #[account(
        init,
        payer = depositor,
        space = 8,
        seeds = [b"nullifier", pool.key().as_ref(), &nullifier],
        bump
    )]
    pub nullifier_marker: Account<'info, NullifierMarker>,
    #[account(mut)]
    pub depositor: Signer<'info>,
    pub system_program: Program<'info, System>,
}
