# Poseidon Domain Separation & Wire Format Specification

## Field & Endianness

- **Scalar field:** BN254 `Fr` (`p = 21888242871839275222246405745257275088548364400416034343698204186575808495617`).
- **Byte encoding:** **32-byte big-endian** throughout (`sol_poseidon`, `groth16-solana`, `snarkjs` converted to BE `[u8; 32]`).
- **Poseidon parameters:** `circomlib`-compatible `x^5` S-box, `Poseidon(t)` matching Solana's `sol_poseidon` syscall (`Parameters::Bn254X5`).

---

## Domain Separation Tags (`DS_*`)

Every Poseidon call prepends a distinct constant field element (ASCII tag interpreted as big-endian `Fr`, or fixed small integer constants pinned prior to setup):

| Tag | Purpose | Hash Wrapper | Inputs |
| :--- | :--- | :--- | :--- |
| `DS_S = 1` | Spend authority derivation | `H_s` | `(DS_S, s_master)` or `(DS_S, a_master, note_index)` |
| `DS_V = 2` | Viewing secret derivation | `H_v` | `(DS_V, vk_master, note_index)` |
| `DS_C = 3` | Note / leaf commitment | `H_c` | v1: `(DS_C, a, r, assetMetadata)`; v2: `(DS_C, C_raw, v, mint, O, isOriginTag, depositor)` |
| `DS_N = 4` | Nullifier | `H_n` | `(DS_N, a, r, leafIndex)` |
| `DS_O = 5` | Origin lineage commitment | `H_o` | `(DS_O, C_0, rho)` |
| `DS_T = 6` | Ephemeral claim ticket | `H_t` | `(DS_T, ownerKey, O_ticket)` |
| `DS_M = 7` | Merkle internal tree node | `H_m` | `(DS_M, left, right)` |

> **Why `DS_M` matters:** Separating 2-input Merkle internal nodes (`H_m(left, right)`) from 2-input note commitments (`H_c(a, r)`) eliminates second-preimage/type-confusion collisions between internal tree nodes and leaves.

---

## `extHash` & `assetMetadata` Truncation

To avoid modulo bias against BN254 `Fr` (`~253.6` bits), truncate `Keccak256` to **248 bits** (clear the top byte / right-shift by 8 bits):

```text
extHash = trunc248(Keccak256(
    recipient      (32B) ||
    relayer        (32B) ||
    protocolFee    (8B LE) ||
    relayerFee     (8B LE) ||
    cpiProgram     (32B) ||
    cpiPayloadHash (32B) ||
    limitParams    (16B) ||
    expirySlot     (8B LE)
))
```

```text
assetMetadata = trunc248(Keccak256(
    mint           (32B) ||
    denomination   (8B LE)
))
```
