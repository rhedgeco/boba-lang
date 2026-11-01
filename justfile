test *args:
    cargo nextest run {{ args }}

clippy *args:
    cargo clippy --workspace --all-targets -- {{ args }}

[no-cd]
lex target:
    cargo run -p boba-analyzer -- lex {{ target }}
