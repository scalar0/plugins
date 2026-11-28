#[derive(Default)]
pub struct LabelQueue {
    pending: Vec<fn(&mut Vec<String>)>,
}

impl LabelQueue {
    pub fn new() -> Self {
        Self::default()
    }

    pub fn enqueue(&mut self, action: fn(&mut Vec<String>)) {
        self.pending.push(action);
    }

    pub fn flush(&mut self, labels: &mut Vec<String>) {
        for action in self.pending.drain(..) {
            action(labels);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::LabelQueue;

    #[test]
    fn flush_runs_a_plain_function() {
        fn write_header(labels: &mut Vec<String>) {
            labels.push(String::from("header"));
        }

        let mut queue = LabelQueue::new();
        let mut labels = Vec::new();
        queue.enqueue(write_header);
        queue.flush(&mut labels);

        assert_eq!(labels, ["header"]);
    }
}
