pub fn read_ticket(bytes: [u8; 8]) -> ticket_types::TicketId {
    ticket_types::TicketId(wire_codec::decode(bytes).0)
}
