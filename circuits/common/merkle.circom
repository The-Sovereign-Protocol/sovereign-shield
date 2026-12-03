pragma circom 2.0.0;

include "circomlib/circuits/bitify.circom";
include "./poseidon_ds.circom";

template DualMux() {
    signal input in[2];
    signal input s;
    signal output out[2];

    // Enforce boolean selector
    s * (1 - s) === 0;
    out[0] <== (in[1] - in[0]) * s + in[0];
    out[1] <== (in[0] - in[1]) * s + in[1];
}

template MerkleInclusionVerifier(levels) {
    signal input leaf;
    signal input path;
    signal input siblings[levels];
    signal output root;

    component pathBits = Num2Bits(levels);
    pathBits.in <== path;

    component selectors[levels];
    component hashers[levels];

    for (var i = 0; i < levels; i++) {
        selectors[i] = DualMux();
        selectors[i].in[0] <== i == 0 ? leaf : hashers[i - 1].out;
        selectors[i].in[1] <== siblings[i];
        selectors[i].s <== pathBits.out[i];

        hashers[i] = HashMerkleNode();
        hashers[i].left <== selectors[i].out[0];
        hashers[i].right <== selectors[i].out[1];
    }

    root <== hashers[levels - 1].out;
}

template DualMerkleProof(levels, expectedAllowed) {
    signal input leaf;
    signal input path;
    signal input stateSiblings[levels];
    signal input aspSiblings[levels];
    signal output stateRoot;
    signal output aspRoot;

    component stateTree = MerkleInclusionVerifier(levels);
    stateTree.leaf <== leaf;
    stateTree.path <== path;
    for (var i = 0; i < levels; i++) {
        stateTree.siblings[i] <== stateSiblings[i];
    }

    component aspTree = MerkleInclusionVerifier(levels);
    aspTree.leaf <== expectedAllowed;
    aspTree.path <== path;
    for (var i = 0; i < levels; i++) {
        aspTree.siblings[i] <== aspSiblings[i];
    }

    stateRoot <== stateTree.root;
    aspRoot <== aspTree.root;
}
