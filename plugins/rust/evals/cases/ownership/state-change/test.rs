#[test]
fn a_rejected_job_can_start_later() {
    struct Job(u8);
    let mut queue = Queue {
        pending: Some(Job(2)),
        active: Some(Job(1)),
    };
    assert!(!queue.start());
    assert_eq!(queue.active.take().map(|job| job.0), Some(1));
    assert!(queue.start());
    assert!(queue.pending.is_none());
    assert!(!queue.start());
    assert_eq!(queue.active.take().map(|job| job.0), Some(2));
    assert!(!queue.start());
    assert!(queue.pending.is_none() && queue.active.is_none());
}
