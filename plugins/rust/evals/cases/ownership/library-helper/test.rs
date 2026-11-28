#[test]
fn callers_can_reuse_the_input() {
    let row = String::from("x,ready");
    assert!(is_ready(&row[2..]));
    assert!(!is_ready(&row));
    assert!(has_ready(&row));
    assert!(!has_ready("x,unready,Ready"));
}
