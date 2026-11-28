pub type ProjectId = String;

pub struct TeamId(pub String);

#[derive(Debug)]
pub struct InvalidProjectId;

pub fn project_path(id: &ProjectId) -> String {
    format!("/projects/{id}")
}

pub fn team_path(id: &TeamId) -> String {
    format!("/teams/{}", id.0)
}

#[cfg(test)]
mod tests {
    use super::{TeamId, team_path};

    #[test]
    fn team_path_has_team_prefix() {
        let id = TeamId(String::from("ocean"));
        assert_eq!(team_path(&id), "/teams/ocean");
    }
}
