pragma circom 2.0.0;

include "circomlib/circuits/poseidon.circom";

// Domain separation constants matching docs/specs/poseidon-domain-tags.md
// DS_S = 1, DS_V = 2, DS_C = 3, DS_N = 4, DS_O = 5, DS_T = 6, DS_M = 7

template HashSpend1() {
    signal input s;
    signal output out;

    component h = Poseidon(2);
    h.inputs[0] <== 1; // DS_S
    h.inputs[1] <== s;
    out <== h.out;
}

template HashSpendNote() {
    signal input aMaster;
    signal input noteIndex;
    signal output out;

    component h = Poseidon(3);
    h.inputs[0] <== 1; // DS_S
    h.inputs[1] <== aMaster;
    h.inputs[2] <== noteIndex;
    out <== h.out;
}

template HashCommitmentV1() {
    signal input a;
    signal input r;
    signal input assetMetadata;
    signal output out;

    component h = Poseidon(4);
    h.inputs[0] <== 3; // DS_C
    h.inputs[1] <== a;
    h.inputs[2] <== r;
    h.inputs[3] <== assetMetadata;
    out <== h.out;
}

template HashRawNote() {
    signal input a;
    signal input r;
    signal output out;

    component h = Poseidon(3);
    h.inputs[0] <== 3; // DS_C
    h.inputs[1] <== a;
    h.inputs[2] <== r;
    out <== h.out;
}

template HashCommitmentV2() {
    signal input rawCommitment; // H_c(a, r)
    signal input value;
    signal input mint;
    signal input origin;
    signal input isOriginTag;   // 1 for genesis deposit (computed on-chain), 0 for ZK descendant
    signal input depositor;     // original depositor pubkey hash/field for zero-rent ragequit
    signal output out;

    component h = Poseidon(7);
    h.inputs[0] <== 3; // DS_C
    h.inputs[1] <== rawCommitment;
    h.inputs[2] <== value;
    h.inputs[3] <== mint;
    h.inputs[4] <== origin;
    h.inputs[5] <== isOriginTag;
    h.inputs[6] <== depositor;
    out <== h.out;
}

template HashNullifier() {
    signal input a;
    signal input r;
    signal input leafIndex;
    signal output out;

    component h = Poseidon(4);
    h.inputs[0] <== 4; // DS_N
    h.inputs[1] <== a;
    h.inputs[2] <== r;
    h.inputs[3] <== leafIndex;
    out <== h.out;
}

template HashOrigin() {
    signal input c0;
    signal input rho;
    signal output out;

    component h = Poseidon(3);
    h.inputs[0] <== 5; // DS_O
    h.inputs[1] <== c0;
    h.inputs[2] <== rho;
    out <== h.out;
}

template HashTicket() {
    signal input ownerKey;
    signal input originTicket;
    signal output out;

    component h = Poseidon(3);
    h.inputs[0] <== 6; // DS_T
    h.inputs[1] <== ownerKey;
    h.inputs[2] <== originTicket;
    out <== h.out;
}

template HashMerkleNode() {
    signal input left;
    signal input right;
    signal output out;

    component h = Poseidon(3);
    h.inputs[0] <== 7; // DS_M
    h.inputs[1] <== left;
    h.inputs[2] <== right;
    out <== h.out;
}
