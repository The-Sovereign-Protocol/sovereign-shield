import assert from "node:assert/strict";
import test from "node:test";
import sdk from "../dist/index.js";

const {
  DOMAIN_TAGS,
  SOVEREIGN_ADDRESSES,
  encodeExtHashPreimage,
  intersectAspBitfields,
  truncate248BigEndian,
} = sdk;

test("truncate248BigEndian clears MSB to avoid BN254 modulo bias", () => {
  const maxDigest = new Uint8Array(32).fill(0xff);
  assert.equal(truncate248BigEndian(maxDigest), (1n << 248n) - 1n);
});

test("encodeExtHashPreimage serializes canonical 168-byte payload", () => {
  const buf = encodeExtHashPreimage({
    recipient: new Uint8Array(32).fill(1),
    relayer: new Uint8Array(32).fill(2),
    protocolFee: 500_000n,
    relayerFee: 100_000n,
    cpiProgram: new Uint8Array(32).fill(3),
    cpiPayloadHash: new Uint8Array(32).fill(4),
    limitParams: new Uint8Array(16).fill(5),
    expirySlot: 312_000_000n,
  });
  assert.equal(buf.length, 168);
  assert.equal(buf[0], 1);
  assert.equal(buf[32], 2);
});

test("intersectAspBitfields performs bitwise AND across ASP sets", () => {
  const aspA = new Uint8Array([0b11010101, 0b10101010]);
  const aspB = new Uint8Array([0b10011100, 0b11100010]);
  assert.deepEqual([...intersectAspBitfields(aspA, aspB)], [0b10010100, 0b10100010]);
});

test("canonical Sovereign addresses & domain tags are unique", () => {
  assert.equal(SOVEREIGN_ADDRESSES.crowdfundTreasury.length, 44);
  assert.equal(SOVEREIGN_ADDRESSES.polVault.length, 44);
  const tags = Object.values(DOMAIN_TAGS);
  assert.equal(new Set(tags).size, tags.length);
});
