use anchor_lang::prelude::*;

#[error_code]
pub enum ShieldError {
    #[msg("Unknown or stale state root outside the root-history ring.")]
    UnknownStateRoot,
    #[msg("Unknown or stale ASP root outside the root-history ring.")]
    UnknownAspRoot,
    #[msg("Transaction slot exceeds proof expiry_slot.")]
    ProofExpired,
    #[msg("Recomputed extHash does not match proof public input.")]
    ExtHashMismatch,
    #[msg("Groth16 proof verification failed.")]
    InvalidProof,
    #[msg("Pending leaf buffer is full; submit a batch_insert first.")]
    PendingBufferFull,
    #[msg("Batch leaves digest does not match PendingBuffer rolling hash.")]
    BatchDigestMismatch,
    #[msg("Vault balance delta does not match v_payout + relayer_fee.")]
    PayoutEscrowMismatch,
    #[msg("Ragequit recipient must equal the original depositor.")]
    UnauthorizedRagequitRecipient,
    #[msg("Instruction not yet wired; Phase 02 verifier integration pending.")]
    Phase02Pending,
}
