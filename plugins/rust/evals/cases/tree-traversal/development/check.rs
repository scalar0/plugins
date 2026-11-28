use imports::{Expr, ExprKind, Span, qualify_import};
use std::ops::Range;

fn expr(range: Range<u32>, kind: ExprKind) -> Expr {
    Expr {
        span: Span {
            start: range.start,
            end: range.end,
        },
        kind,
    }
}

fn name(range: Range<u32>, name: &str) -> Expr {
    expr(range, ExprKind::Name(name.into()))
}

fn qualified(range: Range<u32>, module: &str, name: &str) -> Expr {
    expr(
        range,
        ExprKind::QualifiedName {
            module: module.into(),
            name: name.into(),
        },
    )
}

fn call(range: Range<u32>, callee: Expr, args: Vec<Expr>) -> Expr {
    expr(
        range,
        ExprKind::Call {
            callee: Box::new(callee),
            args,
        },
    )
}

fn binding(range: Range<u32>, name: &str, value: Expr, body: Expr) -> Expr {
    expr(
        range,
        ExprKind::Let {
            name: name.into(),
            value: Box::new(value),
            body: Box::new(body),
        },
    )
}

#[test]
fn qualifies_nested_uses_and_preserves_spans() {
    let input = call(
        0..33,
        name(0..4, "read"),
        vec![
            call(
                5..18,
                name(5..9, "echo"),
                vec![name(10..14, "read"), expr(16..17, ExprKind::Number(7))],
            ),
            qualified(20..32, "local", "read"),
        ],
    );

    let expected = call(
        0..33,
        qualified(0..4, "io", "read"),
        vec![
            call(
                5..18,
                name(5..9, "echo"),
                vec![
                    qualified(10..14, "io", "read"),
                    expr(16..17, ExprKind::Number(7)),
                ],
            ),
            qualified(20..32, "local", "read"),
        ],
    );

    assert_eq!(qualify_import(input, "read", "io"), expected);
}

#[test]
fn uses_the_correct_scope_for_each_child() {
    let input = call(
        0..80,
        name(0..3, "use"),
        vec![
            binding(
                4..45,
                "read",
                name(15..19, "read"),
                binding(21..44, "other", name(33..37, "read"), name(40..44, "read")),
            ),
            binding(47..71, "other", name(59..63, "read"), name(66..70, "read")),
            name(75..79, "read"),
        ],
    );

    let expected = call(
        0..80,
        name(0..3, "use"),
        vec![
            binding(
                4..45,
                "read",
                qualified(15..19, "io", "read"),
                binding(21..44, "other", name(33..37, "read"), name(40..44, "read")),
            ),
            binding(
                47..71,
                "other",
                qualified(59..63, "io", "read"),
                qualified(66..70, "io", "read"),
            ),
            qualified(75..79, "io", "read"),
        ],
    );

    assert_eq!(qualify_import(input, "read", "io"), expected);
}
