pub struct Decoded(pub u64);

pub fn decode(bytes: [u8; 8]) -> Decoded {
    Decoded(u64::from_le_bytes(bytes))
}
