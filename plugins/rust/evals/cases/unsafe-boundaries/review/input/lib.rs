use std::str::{self, Utf8Error};

/// A channel label stores a valid UTF-8 byte sequence.
pub struct ChannelLabel {
    bytes: Vec<u8>,
}

impl ChannelLabel {
    pub fn new(bytes: Vec<u8>) -> Result<Self, Utf8Error> {
        str::from_utf8(&bytes)?;
        Ok(Self { bytes })
    }

    pub fn replace(&mut self, bytes: Vec<u8>) -> Result<(), Utf8Error> {
        str::from_utf8(&bytes)?;
        self.bytes = bytes;
        Ok(())
    }

    pub fn bytes_mut(&mut self) -> &mut [u8] {
        &mut self.bytes
    }

    pub fn as_str(&self) -> &str {
        // SAFETY: The stored bytes are valid UTF-8.
        unsafe { str::from_utf8_unchecked(&self.bytes) }
    }
}
