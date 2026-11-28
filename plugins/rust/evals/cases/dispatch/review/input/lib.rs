#[derive(Debug, PartialEq, Eq)]
pub struct Rejected;

pub trait Edit {
    fn apply(&self, entries: &mut Vec<String>) -> Result<(), Rejected>;
    fn undo(&self, entries: &mut Vec<String>);
}

pub fn apply_batch(edits: &[&dyn Edit], entries: &mut Vec<String>) -> Result<(), Rejected> {
    for (index, edit) in edits.iter().enumerate() {
        if let Err(error) = edit.apply(entries) {
            for completed in &edits[..index] {
                completed.undo(entries);
            }
            return Err(error);
        }
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::{Edit, Rejected, apply_batch};

    struct Append<'a>(&'a str);

    impl Edit for Append<'_> {
        fn apply(&self, entries: &mut Vec<String>) -> Result<(), Rejected> {
            entries.push(String::from(self.0));
            Ok(())
        }

        fn undo(&self, entries: &mut Vec<String>) {
            assert_eq!(entries.pop().as_deref(), Some(self.0));
        }
    }

    struct Reject;

    impl Edit for Reject {
        fn apply(&self, _entries: &mut Vec<String>) -> Result<(), Rejected> {
            Err(Rejected)
        }

        fn undo(&self, _entries: &mut Vec<String>) {
            panic!("This edit did not complete.");
        }
    }

    #[test]
    fn rejection_undoes_one_completed_edit() {
        let draft = String::from("draft");
        let edits: [&dyn Edit; 3] = [&Append(&draft), &Reject, &Append("skipped")];
        let mut entries = vec![String::from("saved")];

        assert_eq!(apply_batch(&edits, &mut entries), Err(Rejected));
        assert_eq!(entries, ["saved"]);
    }
}
