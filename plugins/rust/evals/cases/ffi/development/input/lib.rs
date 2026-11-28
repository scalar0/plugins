pub struct Label {
    text: String,
}

impl Label {
    pub fn new(text: &str) -> Self {
        Self {
            text: text.to_owned(),
        }
    }

    pub fn text(&self) -> &str {
        &self.text
    }
}

#[cfg(test)]
mod tests {
    use super::Label;

    #[test]
    fn keeps_the_label_text_verbatim() {
        let label = Label::new(" Front Desk ");
        assert_eq!(label.text(), " Front Desk ");
    }
}
