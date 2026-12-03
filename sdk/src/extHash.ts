import type { ShieldExtParams } from "./types";

/**
 * Truncates a 32-byte Keccak-256 digest to 248 bits (zeroes the MSB)
 * so the resulting big-endian integer fits cleanly inside BN254 Fr
 * without modulo bias.
 */
export function truncate248BigEndian(digest32: Uint8Array): bigint {
  if (digest32.length !== 32) {
    throw new Error(`Expected 32-byte digest, got ${digest32.length}`);
  }
  let out = 0n;
  for (let i = 1; i < 32; i++) {
    out = (out << 8n) | BigInt(digest32[i]);
  }
  return out;
}

/**
 * Serializes ShieldExtParams into the canonical 160-byte preimage
 * hashed with Keccak-256 on-chain and truncated to 248 bits.
 */
export function encodeExtHashPreimage(params: ShieldExtParams): Uint8Array {
  const buf = new Uint8Array(32 + 32 + 8 + 8 + 32 + 32 + 16 + 8);
  const view = new DataView(buf.buffer);
  let offset = 0;

  const writeBytes = (bytes: Uint8Array, expectedLen: number) => {
    if (bytes.length !== expectedLen) {
      throw new Error(`Expected ${expectedLen} bytes, got ${bytes.length}`);
    }
    buf.set(bytes, offset);
    offset += expectedLen;
  };

  writeBytes(params.recipient, 32);
  writeBytes(params.relayer, 32);
  view.setBigUint64(offset, params.protocolFee, true);
  offset += 8;
  view.setBigUint64(offset, params.relayerFee, true);
  offset += 8;
  writeBytes(params.cpiProgram, 32);
  writeBytes(params.cpiPayloadHash, 32);
  writeBytes(params.limitParams, 16);
  view.setBigUint64(offset, params.expirySlot, true);
  offset += 8;

  return buf;
}

/**
 * Intersects two downloaded sparse ASP bitsets via bitwise AND.
 */
export function intersectAspBitfields(a: Uint8Array, b: Uint8Array): Uint8Array {
  const len = Math.min(a.length, b.length);
  const out = new Uint8Array(len);
  for (let i = 0; i < len; i++) {
    out[i] = a[i] & b[i];
  }
  return out;
}
