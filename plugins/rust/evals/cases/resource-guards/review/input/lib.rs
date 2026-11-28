use std::cell::{Cell, RefCell};

#[derive(Debug, PartialEq, Eq)]
pub struct WorkerOffline;

pub struct ExportPool {
    available: RefCell<Vec<usize>>,
    worker_online: bool,
    last_flush: Cell<Option<usize>>,
}

impl ExportPool {
    pub fn new(capacity: usize, worker_online: bool) -> Self {
        Self {
            available: RefCell::new((0..capacity).collect()),
            worker_online,
            last_flush: Cell::new(None),
        }
    }

    pub fn checkout(&self) -> Option<Export<'_>> {
        let slot = self.available.borrow_mut().pop()?;
        Some(Export {
            pool: self,
            slot: Some(slot),
        })
    }

    pub fn last_flush(&self) -> Option<usize> {
        self.last_flush.get()
    }

    fn flush(&self, slot: usize) -> Result<(), WorkerOffline> {
        if !self.worker_online {
            return Err(WorkerOffline);
        }
        self.last_flush.set(Some(slot));
        Ok(())
    }

    fn release(&self, slot: usize) {
        self.available.borrow_mut().push(slot);
    }
}

pub struct Export<'a> {
    pool: &'a ExportPool,
    slot: Option<usize>,
}

impl Export<'_> {
    pub fn finish(self) -> Result<(), WorkerOffline> {
        if let Some(slot) = self.slot {
            self.pool.flush(slot)?;
            self.pool.release(slot);
        }
        Ok(())
    }

    pub fn discard(mut self) {
        if let Some(slot) = self.slot.take() {
            self.pool.release(slot);
        }
    }
}

impl Drop for Export<'_> {
    fn drop(&mut self) {
        if let Some(slot) = self.slot.take() {
            self.pool.release(slot);
        }
    }
}
