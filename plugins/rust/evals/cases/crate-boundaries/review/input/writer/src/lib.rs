pub fn write_ticket(ticket: ticket_types::TicketId) -> [u8; 8] {
    wire_codec::encode(ticket.0).0
}
