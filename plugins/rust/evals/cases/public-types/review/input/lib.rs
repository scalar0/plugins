#[non_exhaustive]
pub enum JobState {
    Queued,
    Finished,
}

#[non_exhaustive]
pub enum JobEvent {
    Submitted,
    Started,
}

pub fn is_finished(state: JobState) -> bool {
    match state {
        JobState::Queued => false,
        JobState::Finished => true,
    }
}

#[cfg(test)]
mod tests {
    use super::{JobState, is_finished};

    #[test]
    fn finished_jobs_report_completion() {
        assert!(is_finished(JobState::Finished));
    }
}
