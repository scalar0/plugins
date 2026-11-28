use reports::TicketId;

pub fn encode_ticket(ticket: TicketId) -> String {
    format!("ticket={}", ticket.number())
}
