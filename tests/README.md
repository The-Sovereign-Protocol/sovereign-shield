# Integration Tests

Phase 02 test suites (Anchor + LiteSVM / `solana-test-validator`) will cover:
- Deposit -> `PendingLeafBuffer` -> off-chain proven `batch_insert`
- Double-spend rejection on `NullifierMarker` PDA
- Stale `stateRoot` / `aspRoot` rejection outside the 32-entry ring
- `extHash` tamper rejection (recipient, fee split, `limitParams`, `expirySlot`)
- Version 2 origin spoofing prevention (`isOriginTag = 1` only from `deposit`)
- `Ragequit` direct refund without an ASP root
- Atomic `spend_and_cpi` + `redeem_shielded` balance-delta assertion
