use jobs::{JobEvent, JobState};

fn state_label(state: JobState) -> &'static str {
    match state {
        JobState::Queued => "queued",
        JobState::Finished => "finished",
    }
}

fn event_label(event: JobEvent) -> &'static str {
    match event {
        JobEvent::Submitted => "submitted",
        _ => "other",
    }
}

fn main() {
    println!("{}", state_label(JobState::Queued));
    println!("{}", event_label(JobEvent::Submitted));
}
