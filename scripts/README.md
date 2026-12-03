# Section X — Evaluation & Benchmark Plan

Before mainnet deployment (Phase 02 / 03), this directory will house reproducible scripts measuring:

1. **Circuit Constraint Counts & Proving Latency:**
   - `circuits/v1/withdraw_from_subset.circom` (4 public inputs)
   - `circuits/v1/ragequit.circom` (3 public inputs)
   - `circuits/v2/spend_shielded_bet.circom` (8 public inputs, 3 Merkle paths)
   - `circuits/v2/redeem_ticket.circom` (6 public inputs)
   - Browser WASM vs. native `rapidsnark` timings on reference devices.
2. **Solana Compute Unit (CU) Benchmarks:**
   - `alt_bn128` pairing + scalar multiplication (`groth16-solana`) at 4 vs. 8 public inputs.
   - `sol_poseidon` on-chain leaf hashing (`deposit` and `extHash` recomputation).
   - Nullifier PDA `init` + `spend_and_cpi` into Sovereign Predict (verifying `< 450,000 CU` ceiling with `ComputeBudgetProgram`).
3. **Root-Ring Sizing & Rent Measurements:**
   - Measured `ROOT_HISTORY_SIZE` sufficiency vs. WASM proving latency and batcher cadence.
   - Exact lamport rent for `ShieldPoolState`, `PendingLeafBuffer`, and `NullifierMarker` (8B PDA).
4. **LMSR Fixed-Point Accuracy & Directional Rounding:**
   - `Q64.64` `exp`/`ln` error bounds, price monotonicity tests, and `ceil` (buy) / `floor` (sell/redeem) dust-extraction checks under `sum(b_i * ln 2) <= L_max`.
5. **Effective Anonymity Set (`A_eff`) Simulation:**
   - Pruning size-1 disclosures, timing windows, and amount-correlation heuristics on testnet runs.
