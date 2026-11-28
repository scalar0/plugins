#[derive(Debug, PartialEq, Eq)]
pub enum UploadError {
    Busy,
    EmptyPayload,
    WorkerUnavailable,
}

#[derive(Default)]
pub struct UploadSlot {
    busy: bool,
    reject_finish: bool,
    release_count: usize,
    stored_bytes: usize,
}

impl UploadSlot {
    pub fn new(reject_finish: bool) -> Self {
        Self {
            reject_finish,
            ..Self::default()
        }
    }

    pub fn checkout(&mut self) -> Result<Lease<'_>, UploadError> {
        if self.busy {
            return Err(UploadError::Busy);
        }
        self.busy = true;
        Ok(Lease {
            slot: self,
            staged_bytes: 0,
        })
    }

    pub fn release_count(&self) -> usize {
        self.release_count
    }

    pub fn stored_bytes(&self) -> usize {
        self.stored_bytes
    }

    fn store(&mut self, bytes: usize) -> Result<(), UploadError> {
        if self.reject_finish {
            return Err(UploadError::WorkerUnavailable);
        }
        self.stored_bytes += bytes;
        Ok(())
    }

    fn release(&mut self) {
        self.busy = false;
        self.release_count += 1;
    }
}

pub struct Lease<'a> {
    slot: &'a mut UploadSlot,
    staged_bytes: usize,
}

impl Lease<'_> {
    pub fn stage(&mut self, payload: &[u8]) -> Result<(), UploadError> {
        if payload.is_empty() {
            return Err(UploadError::EmptyPayload);
        }
        self.staged_bytes = payload.len();
        Ok(())
    }

    pub fn finish(self) -> Result<(), UploadError> {
        let _ = self.slot.store(self.staged_bytes);
        self.slot.release();
        Ok(())
    }
}

pub fn upload(slot: &mut UploadSlot, payload: &[u8]) -> Result<(), UploadError> {
    let mut lease = slot.checkout()?;
    lease.stage(payload)?;
    lease.finish()
}
