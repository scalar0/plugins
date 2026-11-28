pub struct Queue<T> {
    pub pending: Option<T>,
    pub active: Option<T>,
}

impl<T> Queue<T> {
    pub fn start(&mut self) -> bool {
        todo!()
    }
}
