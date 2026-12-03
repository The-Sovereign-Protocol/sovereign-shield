use anchor_lang::prelude::*;

declare_id!("ASPR111111111111111111111111111111111111111");

pub const ASP_ROOT_RING: usize = 32;

#[program]
pub mod asp_registry {
    use super::*;

    pub fn register_asp(
        ctx: Context<RegisterAsp>,
        min_maturity_slots: u64,
        policy_cid: [u8; 32],
    ) -> Result<()> {
        let asp = &mut ctx.accounts.asp_account;
        asp.authority = ctx.accounts.authority.key();
        asp.min_maturity_slots = min_maturity_slots;
        asp.policy_cid = policy_cid;
        asp.latest_leaf_count = 0;
        asp.slashed = false;
        asp.bump = ctx.bumps.asp_account;
        Ok(())
    }

    pub fn publish_root(
        ctx: Context<PublishRoot>,
        root: [u8; 32],
        leaf_count: u32,
        snapshot_cid: [u8; 32],
    ) -> Result<()> {
        let asp = &mut ctx.accounts.asp_account;
        require!(!asp.slashed, AspError::AspSlashed);
        require!(leaf_count >= asp.latest_leaf_count, AspError::NonMonotonicLeafCount);

        let idx = (asp.ring_cursor as usize) % ASP_ROOT_RING;
        asp.roots[idx] = AspRootEntry {
            root,
            leaf_count,
            snapshot_cid,
            published_slot: Clock::get()?.slot,
        };
        asp.ring_cursor = asp.ring_cursor.wrapping_add(1);
        asp.latest_leaf_count = leaf_count;
        Ok(())
    }
}

#[derive(AnchorSerialize, AnchorDeserialize, Clone, Copy, Default)]
pub struct AspRootEntry {
    pub root: [u8; 32],
    pub leaf_count: u32,
    pub snapshot_cid: [u8; 32],
    pub published_slot: u64,
}

#[account]
pub struct AspAccount {
    pub authority: Pubkey,
    pub min_maturity_slots: u64,
    pub policy_cid: [u8; 32],
    pub latest_leaf_count: u32,
    pub ring_cursor: u16,
    pub slashed: bool,
    pub roots: [AspRootEntry; ASP_ROOT_RING],
    pub bump: u8,
}

#[derive(Accounts)]
pub struct RegisterAsp<'info> {
    #[account(
        init,
        payer = authority,
        space = 8 + 32 + 8 + 32 + 4 + 2 + 1 + (76 * ASP_ROOT_RING) + 1,
        seeds = [b"asp", authority.key().as_ref()],
        bump
    )]
    pub asp_account: Account<'info, AspAccount>,
    #[account(mut)]
    pub authority: Signer<'info>,
    pub system_program: Program<'info, System>,
}

#[derive(Accounts)]
pub struct PublishRoot<'info> {
    #[account(mut, has_one = authority)]
    pub asp_account: Account<'info, AspAccount>,
    pub authority: Signer<'info>,
}

#[error_code]
pub enum AspError {
    #[msg("ASP has been slashed for equivocation.")]
    AspSlashed,
    #[msg("leaf_count must be monotonic across ASP updates.")]
    NonMonotonicLeafCount,
}
