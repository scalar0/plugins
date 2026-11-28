use preview_buffer::{PreviewBuffer, TooLong};

fn main() -> Result<(), TooLong> {
    let mut preview = PreviewBuffer::new();
    preview.replace(b"draft")?;
    let bytes: &[u8] = preview.as_bytes();
    assert_eq!(bytes, b"draft");
    Ok(())
}
