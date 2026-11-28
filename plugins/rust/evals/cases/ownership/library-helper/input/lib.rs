pub fn is_ready(label: &String) -> bool {
    label == "ready"
}

pub fn has_ready(row: &str) -> bool {
    row.split(',').any(|label| is_ready(&label.to_owned()))
}
