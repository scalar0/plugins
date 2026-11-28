pub enum Expr {
    Load(String),
    Literal(i64),
    Call {
        target: Box<Expr>,
        argument: Box<Expr>,
    },
    Deferred(Box<Expr>),
}

#[derive(Debug, Default, PartialEq, Eq)]
pub struct StartupDependencies {
    pub paths: Vec<String>,
    pub calls: usize,
}

pub fn startup_dependencies(expr: &Expr) -> StartupDependencies {
    let mut scan = StartupScan::default();
    scan.visit_expr(expr);
    scan.dependencies
}

trait Visitor {
    fn visit_expr(&mut self, expr: &Expr) {
        match expr {
            Expr::Load(path) => self.visit_load(path),
            Expr::Literal(_) => {}
            Expr::Call { target, argument } => self.visit_call(target, argument),
            Expr::Deferred(body) => self.visit_deferred(body),
        }
    }

    fn visit_load(&mut self, _path: &str) {}

    fn visit_call(&mut self, target: &Expr, argument: &Expr) {
        walk_call(self, target, argument);
    }

    fn visit_deferred(&mut self, body: &Expr) {
        self.visit_expr(body);
    }
}

fn walk_call<V: Visitor + ?Sized>(visitor: &mut V, target: &Expr, argument: &Expr) {
    visitor.visit_expr(target);
    visitor.visit_expr(argument);
}

#[derive(Default)]
struct StartupScan {
    dependencies: StartupDependencies,
}

impl Visitor for StartupScan {
    fn visit_load(&mut self, path: &str) {
        self.dependencies.paths.push(path.to_owned());
    }

    fn visit_call(&mut self, target: &Expr, _argument: &Expr) {
        self.dependencies.calls += 1;
        self.visit_expr(target);
    }

    fn visit_deferred(&mut self, _body: &Expr) {}
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn collects_the_target_of_a_call_with_a_literal_argument() {
        let expr = Expr::Call {
            target: Box::new(Expr::Load("startup".into())),
            argument: Box::new(Expr::Literal(1)),
        };
        assert_eq!(
            startup_dependencies(&expr),
            StartupDependencies {
                paths: vec!["startup".into()],
                calls: 1,
            },
        );
    }

    #[test]
    fn excludes_calls_and_loads_in_a_deferred_body() {
        let expr = Expr::Deferred(Box::new(Expr::Call {
            target: Box::new(Expr::Load("later".into())),
            argument: Box::new(Expr::Literal(1)),
        }));
        assert_eq!(startup_dependencies(&expr), StartupDependencies::default());
    }
}
