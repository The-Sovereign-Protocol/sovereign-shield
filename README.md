# Sovereign Shield

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24772270.svg)](https://doi.org/10.5281/zenodo.24772270)
[![ORCID](https://img.shields.io/badge/ORCID-0009--0007--9023--5370-a6ce39)](https://orcid.org/0009-0007-9023-5370)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)

**Compliant Zero-Knowledge Privacy Pools and Shielded Cross-Program Execution on the Solana Virtual Machine (SVM)**

> **Status:** Design & Phase 02 engineering scaffold (not audited, not deployed to mainnet). No benchmarks or circuit constraint counts are claimed yet; see [Evaluation Plan (`scripts/README.md`)](./scripts/README.md) and [`docs/specs/AUDIT_ERRATA_v1_to_v2.md`](./docs/specs/AUDIT_ERRATA_v1_to_v2.md).

---

## Overview

Sovereign Shield adapts the [Privacy Pools](https://github.com/ameensol/privacy-pools) dual-tree association-set construction (Soleimani; Buterin, Illum, Nadler, Schär & Soleimani, 2023/2024) to Solana (`BN254` Groth16 + `Poseidon` + frontier incremental Merkle trees) and adds:

1. **SVM Concurrency State Model:** `d = 20` filled-subtree frontier (~`0.6 KB`), dual 32-entry root rings (`R_state`, `R_asp`), pending commitment buffer + off-chain-proven batched insertion, and per-spend nullifier PDAs (Base Protocol, ~`0.00095 SOL` per 8-byte account) with a compressed nullifier extension path.
2. **Shielded Cross-Program Invocation (CPI):** Atomic proof verification bound via `extHash` to a Sovereign Predict LMSR / Attention Index CPI payload, `limitParams`, and `expirySlot`, plus a v2 provenance-preserving ticket `T` redemption path.
3. **Voluntary Selective Disclosure & Censorship Escape:** Split `(a, r)` note structure (`a = H_s(s)`) for spend-free auditing, bilateral size-1 association proofs, and permissionless `Ragequit` directly back to the original depositor without an ASP root check.
4. **Protocol-Owned Liquidity (POL) & Bounded-Loss Invariant:** USDC-denominated market collateral and relayer fee settlement, with LMSR liquidity allocated under $\sum_i b_i \ln 2 \le L_{\max}$.

---

## Official On-Chain Addresses (Solana)

| Role | Address |
| :--- | :--- |
| **Community Crowdfund Treasury** | `FiS6qMJDStCdmYFA1cAJLyJzyktkknDNLx62sAfNgLLT` |
| **Sovereign POL & Liquidity Vault** | `GLjBAeSvehAG2hiWGYfnMR86mqRodJrk73gsV6GQqZeU` |

---

## Repository Structure

```text
sovereign-shield/
├── docs/
│   ├── papers/         # Research Paper (Revised), Shield Whitepaper v1.2, Predict Whitepaper v2.2 (PDFs)
│   ├── specs/          # Domain tags, extHash wire format, ASP bitfield schema, Audit Errata (v1 -> v2)
│   └── audits/         # Phase 02/03 audit reports and Phase-2 trusted setup transcripts
├── circuits/
│   ├── common/         # Domain-separated Poseidon wrappers, dual/triple Merkle verifiers
│   ├── v1/             # Fixed-denomination withdraw_from_subset & ragequit
│   └── v2/             # Variable-value spend_shielded_bet, redeem_ticket & batch_insert
├── programs/
│   ├── sovereign-shield/   # Anchor Vault program skeleton (frontier, root rings, nullifier PDA, CPI)
│   └── asp-registry/       # Permissionless multi-ASP root registry, bonds & slashing skeleton
├── sdk/                # TypeScript constants, types & 248-bit truncated Keccak256 extHash builder
├── scripts/            # Section X benchmark & ceremony checklist
└── tests/              # Integration test directory (LiteSVM / anchor-test target)
```

---

## Key Specifications & Errata

Before compiling circuits or running Phase-2 setup ceremonies, review:

- [`docs/specs/AUDIT_ERRATA_v1_to_v2.md`](./docs/specs/AUDIT_ERRATA_v1_to_v2.md) — Critical soundness fixes for v2 `isOriginTag` enforcement, `C_0` third Merkle verification in `R_state`, `mint`/`denomination` isolation, 5-public-input v2 accounting (`C_out` + `T`), zero-rent depositor binding for v2 `Ragequit`, `(a_master, a_i)` viewing keys, and relayer/POL fee separation.
- [`docs/specs/poseidon-domain-tags.md`](./docs/specs/poseidon-domain-tags.md) — Exact BN254 Poseidon domain-separation constants (`DS_C`, `DS_N`, `DS_S`, `DS_V`, `DS_O`, `DS_T`, `DS_M`), endianness (`sol_poseidon` & `groth16-solana`), and `extHash` 248-bit truncation.
- [`docs/specs/asp-bitfield-format.md`](./docs/specs/asp-bitfield-format.md) — Sparse index-keyed ASP bitfield (`1 bit/deposit`), bitwise AND intersection proofs, and multi-ASP slashing rules.

---

## Citation

If you reference Sovereign Shield in research or implementation work, please cite the Zenodo preprint:

> Suhaimi, F. (2026). *Sovereign Shield: Compliant Zero-Knowledge Privacy Pools and Shielded Cross-Program Execution on the Solana Virtual Machine* (Version preprint). Zenodo. https://doi.org/10.5281/zenodo.24772270

```bibtex
@misc{suhaimi_2026_sovereign_shield,
  author       = {Suhaimi, F.},
  title        = {{Sovereign Shield: Compliant Zero-Knowledge Privacy Pools and Shielded Cross-Program Execution on the Solana Virtual Machine}},
  year         = {2026},
  publisher    = {Zenodo},
  version      = {preprint},
  doi          = {10.5281/zenodo.24772270},
  url          = {https://doi.org/10.5281/zenodo.24772270}
}
```

---

## License

MIT License — see [`LICENSE`](./LICENSE).

Lead author: F. Suhaimi · ORCID [`0009-0007-9023-5370`](https://orcid.org/0009-0007-9023-5370) · DOI [`10.5281/zenodo.24772270`](https://doi.org/10.5281/zenodo.24772270).
