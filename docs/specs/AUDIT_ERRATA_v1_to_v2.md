# Audit Errata & Specification Fixes (Research Paper v1 -> Implementation Spec v2)

This document captures cryptographic, SVM, and cross-document errata identified during review of:
- `docs/papers/Sovereign Shield Revised Research Paper.pdf`
- `docs/papers/Sovereign Shield Whitepaper v1.2 (aligned).pdf`
- `docs/papers/Sovereign Predict Whitepaper v2.2 (aligned).pdf`

against [`ameensol/privacy-pools`](https://github.com/ameensol/privacy-pools) and Solana SVM invariants. **All items below must be reflected in circuit and Anchor implementations prior to Phase-2 ceremony and audit.**

---

## 1. Version 2 Origin Spoofing, Value Inflation & `C_0` Binding (Critical)

- **Issue A (Origin Spoofing & Value Inflation):** If `deposit()` accepts an opaque commitment `C = H_c(a, r, v, O)`, a depositor can forge `O = H_c(C_0_victim, rho)` pointing to an unrelated `ALLOWED` deposit or mismatch hidden `v` vs. transferred USDC.
- **Issue B (`C_0` Unbound to `leafIndex_0` in `R_state`):** When `isOrigin = 0`, checking `VerifyMerkle(R_asp, ALLOWED, leafIndex_0, pi_asp) = 1` without checking `C_0` at `leafIndex_0` in `R_state` lets a prover with a `BLOCKED` `C_0` substitute any `ALLOWED` `leafIndex_0` from another user.
- **Required Fix:**
  1. `deposit()` accepts `C_raw = H_c(a, r)` alongside public `(v, mint, depositor)`. The on-chain Vault transfers `v` tokens and computes the genesis leaf via `sol_poseidon`:
     $$\text{leaf}_0 = H_c(C_{\text{raw}}, v, \text{mint}, O = 0, \text{isOriginTag} = 1, \text{depositor})$$
  2. Only ZK-verified `spend_v2` (`C_out`) and `redeem_v2` (`C_new`) instructions may insert leaves with `isOriginTag = 0` and `O != 0`.
  3. When `isOrigin = 0`, `spend_shielded_bet.circom` verifies **three** Merkle proofs:
     - `C_in` (with `isOriginTag_in` matching `isOrigin`) at `leafIndex` in `R_state`.
     - `C_0` (forced `isOriginTag = 1`, `O = 0`) at `leafIndex_0` in `R_state`.
     - `ALLOWED` at `leafIndex_0` in `R_asp`.

## 2. Asset & Denomination Isolation

- Neither `mint` nor v1 `denomination` appeared in v1 `C = H_c(a, r)`.
- **Required Fix:** Either isolate each `(mint, denomination)` in its own Vault PDA + `R_state` tree (v1), or commit `assetMetadata = trunc248(Keccak256(mint || denomination))` into the on-chain leaf (as in `PrivacyPool.sol`). Both are enforced in `circuits/v1/` and `programs/sovereign-shield/`.

## 3. Version 2 Public Input Count (`5+`), Fee Split & Ticket Binding

- Version 1 keeps **4** public inputs (`R_state`, `R_asp`, `N`, `extHash`).
- Version 2 Partial Spend / Shielded Bet **must** expose `C_out` publicly so the Vault can enqueue the change note, making public inputs `(R_state, R_asp, N, C_out, extHash)` (`>= 5` inputs; account for `~10k` extra CU per additional public input in `alt_bn128`).
- Split `w` explicitly inside `extHash` into `betAmount + protocolFee + relayerFee <= v`, and emit a zero-value dummy `C_out` even when `w == v` to avoid leaking full-vs-partial spend.
- Bind ticket `T = H_t(ownerKey, H_o(C_0, rho_ticket))` inside the bet circuit so `T` cannot be forged inside `extHash`. Ephemeral `ownerKey` holds `0 SOL`, so redemption uses a relayer as Solana `fee_payer` reimbursed from `v_payout` via `extHash`.

## 4. Zero-Rent `Ragequit` for Both Genesis & Descendant Notes

- Storing a 32-byte `depositor` pubkey per deposit in a separate account contradicts the `~2–4 KB` tree state budget (`~0.0011 SOL/deposit`).
- **Required Fix:** Hash `depositor` directly into the genesis leaf on-chain (`0` extra rent). Normal spends keep `depositor` as a private witness; `Ragequit` (for either `isOrigin = 1` or `isOrigin = 0`) exposes `depositor` publicly, proves lineage back to `C_0`, consumes `N`, and refunds `v` directly to `depositor` with no `R_asp` check.

## 5. Viewing-Key Hierarchy `(a_master, vk_master)`

- `vk_master` alone cannot derive `a = H_s(s)`. Reusing a single `a` across notes links separate per-note disclosures `(a, r_1)` and `(a, r_2)`.
- **Required Fix:** Derive `a_master = H_s(s_master)`, `a_i = H_s(a_master, i)`, and `r_i = H_v(vk_master, i)`. Disclosing `(a_i, r_i, leafIndex)` reveals only note `i`; disclosing `(a_master, vk_master)` enables full-wallet read-only auditing without spend authority `s_master`.

## 6. Relayer vs. POL Fee Split & Cross-Document Alignment

- Separate **relayer reimbursement + fee** (paid to `relayer`, covering Solana base fee + `~0.00095 SOL` nullifier rent, settled in USDC for USDC pools) from the **protocol shielded fee** (routed to POL Vault `GLjBAeSvehAG2hiWGYfnMR86mqRodJrk73gsV6GQqZeU`).
- Align `Whitepaper v1.2` to state that:
  - Base protocol uses **PDA nullifiers** (deferred Light Protocol compressed nullifiers are an extension).
  - Shielded CPI bets into Sovereign Predict draw from the **USDC Vault** so LMSR `b ln 2` solvency is insulated from SOL price moves.
  - Redemption path `T` belongs to **v2 (Phase 04)**.

## 7. SVM Wire-Format & Engine II Guardrails

- Use **248-bit truncation** (`Keccak256(...) >> 8`) instead of `mod p` for `extHash` and `assetMetadata` to eliminate BN254 modulo bias.
- Require **Solana v0 Versioned Transactions + Address Lookup Tables (ALTs)** for shielded CPI bets (12–18 accounts + 256-byte proof) to stay within the `1,232`-byte transaction packet cap, and prepend `ComputeBudgetProgram::setComputeUnitLimit(450_000+)`.
- Clarify that `b ln 2` applies to Engine I (LMSR); Engine II (0–100 Attention Index) requires explicit open-interest caps and margin/insurance-fund rules bound to `direction` and `leverage` in `cpiPayload`.
