export const SOVEREIGN_ADDRESSES = {
  crowdfundTreasury: "FiS6qMJDStCdmYFA1cAJLyJzyktkknDNLx62sAfNgLLT",
  polVault: "GLjBAeSvehAG2hiWGYfnMR86mqRodJrk73gsV6GQqZeU",
  shieldProgramId: "Sh1eLd1111111111111111111111111111111111111",
  aspRegistryProgramId: "ASPR111111111111111111111111111111111111111",
} as const;

export const DOMAIN_TAGS = {
  DS_S: 1n,
  DS_V: 2n,
  DS_C: 3n,
  DS_N: 4n,
  DS_O: 5n,
  DS_T: 6n,
  DS_M: 7n,
} as const;

export interface ShieldExtParams {
  recipient: Uint8Array;      // 32 bytes
  relayer: Uint8Array;        // 32 bytes
  protocolFee: bigint;        // u64 (USDC micro-units or lamports)
  relayerFee: bigint;         // u64
  cpiProgram: Uint8Array;     // 32 bytes
  cpiPayloadHash: Uint8Array; // 32 bytes
  limitParams: Uint8Array;    // 16 bytes (slippage / max index bounds)
  expirySlot: bigint;         // u64
}

export interface AspBitfieldSnapshot {
  aspId: string;
  rootHex: string;
  leafCount: number;
  minMaturitySlots: number;
  bitsetBase64: string;
}
