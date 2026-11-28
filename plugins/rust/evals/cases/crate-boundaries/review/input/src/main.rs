fn main() {
    let ticket = reader::read_ticket(42_u64.to_le_bytes());
    let _bytes = writer::write_ticket(ticket);
}
