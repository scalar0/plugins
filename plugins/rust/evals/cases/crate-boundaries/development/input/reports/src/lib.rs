#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct TicketId(u64);

impl TicketId {
    pub fn new(number: u64) -> Self {
        Self(number)
    }

    pub fn number(self) -> u64 {
        self.0
    }
}

pub fn render_ticket(ticket: TicketId) -> String {
    renderer::render_ticket_number(ticket.number())
}
