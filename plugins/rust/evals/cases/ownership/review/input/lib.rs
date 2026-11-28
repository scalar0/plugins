use std::sync::Arc;

pub struct Published {
    pub draft: String,
    pub snapshot: String,
    pub label: String,
    pub schema: Arc<[u8]>,
}

pub fn publish(mut draft: String, label: String, schema: &Arc<[u8]>) -> Published {
    let snapshot = draft.clone();
    draft.make_ascii_uppercase();
    Published {
        draft,
        snapshot,
        label: label.clone(),
        schema: Arc::clone(schema),
    }
}
