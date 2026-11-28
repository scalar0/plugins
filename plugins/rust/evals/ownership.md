---
skill: 'rust:ownership'
pilot:
    date: '2026-11-28'
    codex_cli: '0.172.0'
    model: 'gpt-6.2-astra'
    reasoning_effort: 'max'
    rustc: '1.100.1'
---

# Rust ownership evaluation

## Pilot results

| Case                     | Baseline         | Skill enabled | Paired result | Ownership skill read when enabled |
| ------------------------ | ---------------- | ------------- | ------------- | --------------------------------- |
| Library helper           | Pass             | Pass          | Equal         | Yes                               |
| Application state change | Pass             | Pass          | Equal         | Yes                               |
| Code review              | Extra commentary | Pass          | Better        | Yes                               |
| Rustdoc link repair      | Pass             | Pass          | Equal         | No                                |

Both reviews located the redundant `label.clone()` and proposed moving `label`.
The baseline also explained the justified snapshot and shared handle.
Both rustdoc sessions read `doc-rs`.

The three unchanged cases reused their baseline runs after the review rule changed.
Both final review sessions used an in-place text edit to isolate the redundant copy.

## Cases

- [Library helper](cases/ownership/library-helper/criteria.md)
- [Application state change](cases/ownership/state-change/criteria.md)
- [Code review](cases/ownership/review/criteria.md)
- [Rustdoc link repair](cases/ownership/rustdoc/criteria.md)

Use the [shared evaluation protocol](protocol.md) for new pairs.
The shared runner also evaluated these cases with Sol. [Sol results](results.md)
