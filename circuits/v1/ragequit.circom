pragma circom 2.0.0;

include "../common/poseidon_ds.circom";
include "../common/merkle.circom";

// Permissionless censorship-escape (Ragequit) circuit.
// Requires NO R_asp check; forces payout directly back to original depositor
// via extHash (verified on-chain against recipient == depositor).

template RagequitV1(levels) {
    // Public inputs
    signal input stateRoot;
    signal input nullifier;
    signal input extHash;

    // Private inputs
    signal input s;
    signal input r;
    signal input leafIndex;
    signal input assetMetadata;
    signal input stateSiblings[levels];

    component spendHasher = HashSpend1();
    spendHasher.s <== s;

    component commitHasher = HashCommitmentV1();
    commitHasher.a <== spendHasher.out;
    commitHasher.r <== r;
    commitHasher.assetMetadata <== assetMetadata;

    component nullHasher = HashNullifier();
    nullHasher.a <== spendHasher.out;
    nullHasher.r <== r;
    nullHasher.leafIndex <== leafIndex;
    nullifier === nullHasher.out;

    component stateTree = MerkleInclusionVerifier(levels);
    stateTree.leaf <== commitHasher.out;
    stateTree.path <== leafIndex;
    for (var i = 0; i < levels; i++) {
        stateTree.siblings[i] <== stateSiblings[i];
    }
    stateRoot === stateTree.root;

    signal extSquare;
    extSquare <== extHash * extHash;
}

component main { public [stateRoot, nullifier, extHash] } = RagequitV1(20);
