# dense 💎

> why use many word when one precise word do trick

A [Claude Code](https://claude.com/claude-code) skill. Smart caveman with a PhD vocabulary: cuts the fluff like caveman, but instead of just **deleting** words, it **substitutes** multi-word explanations with one precise technical term, named pattern, or symbol. Fewer tokens, *sharper* meaning.

## Before / After

**Plain (36 tokens):**

> This function makes a separate database query for every item inside the loop, so N items produce N extra queries. Fetch all the related rows in a single query before the loop instead.

**Caveman — deletion (23 tokens):**

> Function query DB every item in loop. N items = N extra queries. Fetch all rows one query before loop.

**Dense — substitution (17 tokens):**

> N+1 query in loop → batch-fetch before loop (`WHERE id IN (...)`).

Half the tokens of plain. Fewer than caveman. And the only version that **names the problem**.

Sharper at smaller scale too:

| | Output | Tokens |
|---|---|---|
| Plain | "Sometimes two threads update the same value at the same time and one of the updates silently disappears." | 19 |
| Caveman | "Two thread write same value same time. One write lost sometimes." | 13 |
| **Dense** | "Race condition — lost update." | **6** |

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/<YOUR_GITHUB_USERNAME>/dense/main/install.sh | bash
```

Or from a clone:

```bash
git clone https://github.com/<YOUR_GITHUB_USERNAME>/dense.git && cd dense && ./install.sh
```

Copies `SKILL.md` to `~/.claude/skills/dense/`. Safe to re-run.

> Publishing a fork? Replace `<YOUR_GITHUB_USERNAME>` in README.md and install.sh — the curl one-liner 404s until you do.

**Other agents (Codex, Cursor, …):** copy the body of `SKILL.md` into that agent's rules file (`AGENTS.md`, `.cursorrules`, etc.).

## Usage

| Say | Get |
|-----|-----|
| `/dense` or "be dense" | Default mode (full) |
| `/dense lite` | Substitution only, full sentences kept |
| `/dense full` | Substitution + deletion + symbols |
| `/dense max` | Tables/signatures/symbols maximal, fragments OK |
| "stop dense" / "normal mode" | Back to normal |

Also auto-triggers when you ask for token efficiency.

## Why not just caveman?

[caveman](https://github.com/JuliusBrussee/caveman) compresses by **deletion**: drop articles, filler, hedging. Works, but past a point deletion erodes meaning — "make read write atomic" is short and vague.

dense compresses by **substitution**: the concept a sentence paraphrases usually has an exact name — *N+1 query*, *race condition*, *single source of truth*, *pure*, *O(N)*. Naming it deletes the whole explanation **and** removes ambiguity. Deletion is only the second pass.

The metric is **information per token**, not token count. Sometimes dense costs a token more than caveman ([benchmark](BENCHMARK.md) scenarios 2–3: +1 token) — and is still the better trade, because the reader no longer has to re-derive what you meant.

One hard rule: **never compress past one-pass readability.** If the reader has to pause and decode, the compression failed — dense unwinds it. Sweet spot, not minimum.

## Benchmarks

3 scenarios, same content in plain / caveman-deletion / dense-substitution. Measured with tiktoken `o200k_base` — full texts and method in [BENCHMARK.md](BENCHMARK.md).

| | Tokens (3 scenarios total) | vs plain | One-pass readable? |
|---|---|---|---|
| Plain | 117 | — | ✅ (verbose) |
| Caveman deletion | 67 | −43% | ⚠️ concepts unnamed, fixes underspecified |
| **Dense substitution** | **63** | **−46%** | ✅ named concepts, exact fixes |

## Roadmap

- Multi-agent mirror (dense-compressed subagent outputs)
- Subskills (`dense-commit`, `dense-review`)
- Hook-based auto-activation
- Statusline token counter
- CI sync for agent rules-file mirrors
- PowerShell installer

## License

[MIT](LICENSE)
