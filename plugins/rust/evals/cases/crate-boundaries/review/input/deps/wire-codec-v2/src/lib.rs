pub struct Encoded(pub [u8; 8]);

pub fn encode(number: u64) -> Encoded {
    Encoded(number.to_le_bytes())
}
