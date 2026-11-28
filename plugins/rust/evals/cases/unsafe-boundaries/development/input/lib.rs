const CAPACITY: usize = 8;

#[derive(Debug, PartialEq, Eq)]
pub struct TooLong;

pub struct PreviewBuffer {
    bytes: [u8; CAPACITY],
    length: usize,
}

impl PreviewBuffer {
    pub fn new() -> Self {
        Self {
            bytes: [0; CAPACITY],
            length: 0,
        }
    }

    pub fn replace(&mut self, bytes: &[u8]) -> Result<(), TooLong> {
        let length = bytes.len().min(self.bytes.len());
        self.bytes[..length].copy_from_slice(&bytes[..length]);
        self.length = length;
        Ok(())
    }

    pub fn as_bytes(&self) -> &[u8] {
        // SAFETY: `new` and `replace` keep the length within the array.
        unsafe { self.bytes.get_unchecked(..self.length) }
    }
}
