pragma circom 2.0.0;

include "circomlib/circuits/comparators.circom";
include "../common/poseidon_ds.circom";
include "../common/merkle.circom";

// Version 2 Partial-Spend & Shielded CPI Bet circuit.
// Incorporates all AUDIT_ERRATA_v1_to_v2.md fixes:
//  - isOriginTag enforced inside leaf preimage (prevents origin spoofing on deposit)
//  - Third Merkle inclusion check verifying C_0 (with isOriginTag == 1) sits at leafIndex0 in R_state
//  - Public change note C_out (always emitted; value = 0 if full spend)
//  - Claim ticket T = H_t(ownerKey, H_o(C_0, rhoTicket)) verified in-circuit
//  - Hierarchical spend authority a_i = H_s(H_s(sMaster), noteIndex)

template SpendShieldedBetV2(levels, expectedAllowed) {
    // Public inputs (7 inputs)
    signal input stateRoot;
    signal input aspRoot;
    signal input nullifier;
    signal input mint;
    signal input spendAmount;   // w = betAmount + protocolFee + relayerFee
    signal input changeCommit;  // C_out (enqueued into pending buffer on-chain)
    signal input ticketCommit;  // T = H_t(ownerKey, H_o(C_0, rhoTicket))
    signal input extHash;

    // Private witnesses
    signal input sMaster;
    signal input noteIndexIn;
    signal input rIn;
    signal input valueIn;
    signal input leafIndex;
    signal input originIn;
    signal input isOrigin;      // 1 if genesis deposit, 0 if descendant note
    signal input depositor;     // carried privately into C_out for zero-rent v2 ragequit

    // Lineage root C_0 witnesses (used when isOrigin == 0)
    signal input c0Raw;
    signal input c0Value;
    signal input c0LeafIndex;
    signal input rhoIn;
    signal input c0StateSiblings[levels];

    // Change note witnesses
    signal input noteIndexOut;
    signal input rOut;
    signal input rhoOut;

    // Ticket witnesses
    signal input ownerKey;
    signal input rhoTicket;

    // Merkle paths for input note & ASP
    signal input stateSiblings[levels];
    signal input aspSiblings[levels];

    // Boolean constraint
    isOrigin * (1 - isOrigin) === 0;

    // Range checks: 0 <= spendAmount <= valueIn (64-bit token amounts)
    component valueBits = Num2Bits(64);
    valueBits.in <== valueIn;
    component spendBits = Num2Bits(64);
    spendBits.in <== spendAmount;
    component leq = LessEqThan(64);
    leq.in[0] <== spendAmount;
    leq.in[1] <== valueIn;
    leq.out === 1;

    signal valueOut <== valueIn - spendAmount;

    // Hierarchical spend authority: aMaster = H_s(sMaster), aIn = H_s(aMaster, noteIndexIn)
    component masterAuth = HashSpend1();
    masterAuth.s <== sMaster;

    component inAuth = HashSpendNote();
    inAuth.aMaster <== masterAuth.out;
    inAuth.noteIndex <== noteIndexIn;

    component rawIn = HashRawNote();
    rawIn.a <== inAuth.out;
    rawIn.r <== rIn;

    // If isOrigin == 1, originIn MUST be 0
    isOrigin * originIn === 0;

    // Input leaf commitment
    component cInHasher = HashCommitmentV2();
    cInHasher.rawCommitment <== rawIn.out;
    cInHasher.value <== valueIn;
    cInHasher.mint <== mint;
    cInHasher.origin <== originIn;
    cInHasher.isOriginTag <== isOrigin;
    cInHasher.depositor <== depositor;

    // Nullifier bound to leafIndex
    component nullHasher = HashNullifier();
    nullHasher.a <== inAuth.out;
    nullHasher.r <== rIn;
    nullHasher.leafIndex <== leafIndex;
    nullifier === nullHasher.out;

    // Verify C_in in R_state at leafIndex
    component inStateTree = MerkleInclusionVerifier(levels);
    inStateTree.leaf <== cInHasher.out;
    inStateTree.path <== leafIndex;
    for (var i = 0; i < levels; i++) {
        inStateTree.siblings[i] <== stateSiblings[i];
    }
    stateRoot === inStateTree.root;

    // Genesis commitment C_0: when isOrigin == 0, prove C_0 (with origin=0, isOriginTag=1)
    // sits at c0LeafIndex in R_state and equals preimage of originIn = H_o(C_0, rhoIn).
    component c0Hasher = HashCommitmentV2();
    c0Hasher.rawCommitment <== c0Raw;
    c0Hasher.value <== c0Value;
    c0Hasher.mint <== mint;
    c0Hasher.origin <== 0;
    c0Hasher.isOriginTag <== 1;
    c0Hasher.depositor <== depositor;

    component originInCheck = HashOrigin();
    originInCheck.c0 <== c0Hasher.out;
    originInCheck.rho <== rhoIn;
    (1 - isOrigin) * (originIn - originInCheck.out) === 0;

    component c0StateTree = MerkleInclusionVerifier(levels);
    c0StateTree.leaf <== c0Hasher.out;
    c0StateTree.path <== c0LeafIndex;
    for (var i = 0; i < levels; i++) {
        c0StateTree.siblings[i] <== c0StateSiblings[i];
    }
    (1 - isOrigin) * (stateRoot - c0StateTree.root) === 0;

    // Effective C_0 and effective ASP leaf index
    signal effectiveC0 <== (cInHasher.out - c0Hasher.out) * isOrigin + c0Hasher.out;
    signal effectiveAspIdx <== (leafIndex - c0LeafIndex) * isOrigin + c0LeafIndex;

    // Verify ALLOWED in R_asp at effectiveAspIdx
    component aspTree = MerkleInclusionVerifier(levels);
    aspTree.leaf <== expectedAllowed;
    aspTree.path <== effectiveAspIdx;
    for (var i = 0; i < levels; i++) {
        aspTree.siblings[i] <== aspSiblings[i];
    }
    aspRoot === aspTree.root;

    // Build change note C_out with isOriginTag = 0 and O_out = H_o(effectiveC0, rhoOut)
    component outAuth = HashSpendNote();
    outAuth.aMaster <== masterAuth.out;
    outAuth.noteIndex <== noteIndexOut;

    component rawOut = HashRawNote();
    rawOut.a <== outAuth.out;
    rawOut.r <== rOut;

    component originOutHasher = HashOrigin();
    originOutHasher.c0 <== effectiveC0;
    originOutHasher.rho <== rhoOut;

    component cOutHasher = HashCommitmentV2();
    cOutHasher.rawCommitment <== rawOut.out;
    cOutHasher.value <== valueOut;
    cOutHasher.mint <== mint;
    cOutHasher.origin <== originOutHasher.out;
    cOutHasher.isOriginTag <== 0;
    cOutHasher.depositor <== depositor;
    changeCommit === cOutHasher.out;

    // Claim ticket commitment T = H_t(ownerKey, H_o(effectiveC0, rhoTicket))
    component originTicketHasher = HashOrigin();
    originTicketHasher.c0 <== effectiveC0;
    originTicketHasher.rho <== rhoTicket;

    component ticketHasher = HashTicket();
    ticketHasher.ownerKey <== ownerKey;
    ticketHasher.originTicket <== originTicketHasher.out;
    ticketCommit === ticketHasher.out;

    // Anti-malleability binding for extHash
    signal extSquare;
    extSquare <== extHash * extHash;
}

component main {
    public [
        stateRoot,
        aspRoot,
        nullifier,
        mint,
        spendAmount,
        changeCommit,
        ticketCommit,
        extHash
    ]
} = SpendShieldedBetV2(20, 11954255677048767585730959529592939615262310191150853775895456173962480955685);
