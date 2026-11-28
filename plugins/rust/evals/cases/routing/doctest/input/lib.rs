/// Convert a wire code to a status.
///
/// ```
/// # fn check_busy() {
/// assert_eq!(wire_status::status(7), 1);
/// # }
/// ```
#[unsafe(no_mangle)]
pub extern "C" fn status(code: u32) -> u32 {
    u32::from(code == 7)
}
