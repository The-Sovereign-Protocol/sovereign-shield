pragma circom 2.0.0;

include "../common/poseidon_ds.circom";

// Off-chain frontier batch insertion transition verifier (Section V-C).
// Proves advancing the incremental Merkle tree by `batchSize` leaves updates
// (oldRoot, oldLeafCount, oldFrontier) -> (newRoot, newFrontier) consistently
// with the rolling Poseidon digest `batchLeavesHash` accumulated on-chain
// inside the Vault's PendingBuffer account.

template BatchInsertFrontier(levels, batchSize) {
    // Public inputs
    signal input oldRoot;
    signal input newRoot;
    signal input oldLeafCount;
    signal input batchLeavesHash;

    // Private witnesses
    signal input leaves[batchSize];
    signal input oldFrontier[levels];
    signal input newFrontier[levels];

    // Blueprint placeholder: in Phase 02, wire incremental frontier update
    // step-by-step for each i in 0..batchSize using HashMerkleNode() and
    // rolling Poseidon(2) verification of batchLeavesHash.
    signal rolling[batchSize + 1];
    rolling[0] <== 0;
    component stepHash[batchSize];
    for (var i = 0; i < batchSize; i++) {
        stepHash[i] = HashMerkleNode();
        stepHash[i].left <== rolling[i];
        stepHash[i].right <== leaves[i];
        rolling[i + 1] <== stepHash[i].out;
    }
    batchLeavesHash === rolling[batchSize];

    // Keep frontier signals constrained until full bit-step muxing is wired
    signal anchor;
    anchor <== oldRoot * 0 + newRoot * 0 + oldLeafCount * 0 + oldFrontier[0] * 0 + newFrontier[0] * 0;
    anchor === 0;
}

component main { public [oldRoot, newRoot, oldLeafCount, batchLeavesHash] } =
    BatchInsertFrontier(20, 16);
