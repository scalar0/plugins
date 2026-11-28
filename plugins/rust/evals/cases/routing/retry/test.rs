#[test]
fn rejected_job_can_move_into_another_slot() {
    struct Job(u8);
    let mut busy = Some(Job(1));
    let rejected = offer(&mut busy, Job(2)).err().unwrap();
    assert_eq!(busy.unwrap().0, 1);
    let mut idle = None;
    assert!(offer(&mut idle, rejected).is_ok());
    assert_eq!(idle.unwrap().0, 2);
}
