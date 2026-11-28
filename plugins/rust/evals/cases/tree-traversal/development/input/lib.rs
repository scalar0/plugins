#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Span {
    pub start: u32,
    pub end: u32,
}

#[derive(Debug, PartialEq, Eq)]
pub struct Expr {
    pub span: Span,
    pub kind: ExprKind,
}

#[derive(Debug, PartialEq, Eq)]
pub enum ExprKind {
    Name(String),
    QualifiedName {
        module: String,
        name: String,
    },
    Number(i64),
    Call {
        callee: Box<Expr>,
        args: Vec<Expr>,
    },
    Let {
        name: String,
        value: Box<Expr>,
        body: Box<Expr>,
    },
}

pub fn qualify_import(mut expr: Expr, import: &str, module: &str) -> Expr {
    expr.kind = match expr.kind {
        ExprKind::Name(name) if name == import => ExprKind::QualifiedName {
            module: module.to_owned(),
            name,
        },
        kind => kind,
    };
    expr
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn qualifies_a_root_name() {
        let span = Span { start: 0, end: 4 };
        let expr = Expr {
            span,
            kind: ExprKind::Name("read".into()),
        };

        assert_eq!(
            qualify_import(expr, "read", "io"),
            Expr {
                span,
                kind: ExprKind::QualifiedName {
                    module: "io".into(),
                    name: "read".into(),
                },
            },
        );
    }
}
