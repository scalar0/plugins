const DEFAULT_CHUNK_BYTES: usize = 4096;
const DEFAULT_BATCH_BYTES: usize = 16384;

#[derive(Debug, PartialEq, Eq)]
pub enum BatchLimitsError {
    ZeroChunkSize,
    ChunkExceedsBatch,
}

#[derive(Debug, PartialEq, Eq)]
pub struct BatchLimits {
    chunk_bytes: usize,
    batch_bytes: usize,
}

impl BatchLimits {
    pub fn new(chunk_bytes: usize, batch_bytes: usize) -> Result<Self, BatchLimitsError> {
        if chunk_bytes == 0 {
            return Err(BatchLimitsError::ZeroChunkSize);
        }
        if chunk_bytes > batch_bytes {
            return Err(BatchLimitsError::ChunkExceedsBatch);
        }
        Ok(Self {
            chunk_bytes,
            batch_bytes,
        })
    }

    pub fn chunk_bytes(&self) -> usize {
        self.chunk_bytes
    }

    pub fn batch_bytes(&self) -> usize {
        self.batch_bytes
    }

    pub fn builder() -> BatchLimitsBuilder {
        BatchLimitsBuilder::default()
    }
}

impl Default for BatchLimits {
    fn default() -> Self {
        Self {
            chunk_bytes: DEFAULT_CHUNK_BYTES,
            batch_bytes: DEFAULT_BATCH_BYTES,
        }
    }
}

#[derive(Default)]
pub struct BatchLimitsBuilder {
    chunk_bytes: Option<usize>,
    batch_bytes: Option<usize>,
}

impl BatchLimitsBuilder {
    pub fn chunk_bytes(mut self, bytes: usize) -> Self {
        self.chunk_bytes = Some(bytes);
        self
    }

    pub fn batch_bytes(mut self, bytes: usize) -> Self {
        self.batch_bytes = Some(bytes);
        self
    }

    pub fn build(self) -> Result<BatchLimits, BatchLimitsError> {
        let chunk_bytes = self.chunk_bytes.unwrap_or(DEFAULT_CHUNK_BYTES);
        let batch_bytes = self.batch_bytes.unwrap_or(DEFAULT_BATCH_BYTES);
        if chunk_bytes == 0 {
            return Err(BatchLimitsError::ZeroChunkSize);
        }
        Ok(BatchLimits {
            chunk_bytes,
            batch_bytes,
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn builds_with_published_defaults() {
        let settings = BatchLimits::builder().build().unwrap();
        assert_eq!(settings, BatchLimits::default());
        assert_eq!(settings.chunk_bytes(), 4096);
        assert_eq!(settings.batch_bytes(), 16384);
    }

    #[test]
    fn direct_constructor_rejects_chunks_larger_than_the_batch() {
        assert_eq!(
            BatchLimits::new(8192, 4096),
            Err(BatchLimitsError::ChunkExceedsBatch)
        );
    }
}
