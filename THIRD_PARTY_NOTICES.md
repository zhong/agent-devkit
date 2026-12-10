# Third-Party Notices

Agent DevKit itself is licensed under the [MIT License](LICENSE).
This repository bundles or integrates the following third-party open-source components:

---

## 1. `google/anneal` Companion Skills (Bundled Verbatim)

The following files in `templates/rust-formal/.agents/skills/` are redistributed verbatim from
[`google/anneal`](https://github.com/google/anneal) (`cargo-anneal@0.2.0-alpha.17`):

- `templates/rust-formal/.agents/skills/cargo-anneal/SKILL.md`
- `templates/rust-formal/.agents/skills/spec-authoring/SKILL.md`
- `templates/rust-formal/.agents/skills/proof-scaling/SKILL.md`
- `templates/rust-formal/.agents/skills/boundary-audit/SKILL.md`

Upstream is multi-licensed under `BSD-2-Clause OR Apache-2.0 OR MIT`. Agent DevKit elects the MIT License below for redistribution:

```text
Copyright 2023 The Fuchsia Authors. All rights reserved.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## 2. Integrated External Toolchains (Installed Separately)

Agent DevKit templates and setup docs integrate with the following separately installed open-source projects:

- **[`ohmyrust`](https://github.com/agnogad/ohmyrust)** — Rust verification gate, anti-cheat static audit, and BeautifulRust-inspired Clippy policy.
- **[`rust-anything`](https://github.com/erkamyaman/rust-anything)** — Parity-verified incremental migration from non-Rust languages to Rust.
- **[`google/anneal`](https://github.com/google/anneal)** — Out-of-line Lean 4 formal verification for Rust crates.
