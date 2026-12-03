pragma circom 2.0.0;

include "../common/poseidon_ds.circom";

// Version 2 Provenance-Preserving Redemption circuit.
// Proves that public ticketCommit T and public newCommit C_new share the same
// genesis commitment C_0 without revealing C_0 on-chain.
// The on-chain Vault verifies token balance delta == payoutValue + relayerFee.

template RedeemTicketV2() {
    // Public inputs
    signal input ticketCommit; // T read from Sovereign Predict claim ticket PDA
    signal input ownerKey;     // Ephemeral claim ticket owner key (must sign tx)
    signal input mint;
    signal input payoutValue;  // v_payout verified by Vault balance delta
    signal input newCommit;    // C_new deposited into Vault pending buffer
    signal input extHash;      // binds relayer, relayerFee, expirySlot

    // Private witnesses
    signal input c0;
    signal input rhoTicket;
    signal input rhoNew;
    signal input rawNew;       // H_c(a_new, r_new)
    signal input depositor;    // preserved for zero-rent v2 ragequit

    // 1. Verify T = H_t(ownerKey, H_o(c0, rhoTicket))
    component oTicket = HashOrigin();
    oTicket.c0 <== c0;
    oTicket.rho <== rhoTicket;

    component tHasher = HashTicket();
    tHasher.ownerKey <== ownerKey;
    tHasher.originTicket <== oTicket.out;
    ticketCommit === tHasher.out;

    // 2. Verify C_new carries O' = H_o(c0, rhoNew) and isOriginTag = 0
    component oNew = HashOrigin();
    oNew.c0 <== c0;
    oNew.rho <== rhoNew;

    component cNewHasher = HashCommitmentV2();
    cNewHasher.rawCommitment <== rawNew;
    cNewHasher.value <== payoutValue;
    cNewHasher.mint <== mint;
    cNewHasher.origin <== oNew.out;
    cNewHasher.isOriginTag <== 0;
    cNewHasher.depositor <== depositor;
    newCommit === cNewHasher.out;

    // 3. Anti-malleability binding
    signal extSquare;
    extSquare <== extHash * extHash;
}

component main {
    public [ticketCommit, ownerKey, mint, payoutValue, newCommit, extHash]
} = RedeemTicketV2();
