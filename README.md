# dense 💎

> why use many word when one precise word do trick

A [Claude Code](https://claude.com/claude-code) skill. Compresses by **substitution**, not deletion: multi-word explanations become the one exact technical term, named pattern, or notation. Fewer tokens, *sharper* meaning.

It ships **no lexicon**. A frontier model already holds the full technical vocabulary of every field — the skill is pure policy: *never paraphrase a concept that has a name*, let implication carry the rest, and never compress past one-pass readability.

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
curl -fsSL https://raw.githubusercontent.com/codespermuted/dense/main/install.sh | bash
```

Or from a clone:

```bash
git clone https://github.com/codespermuted/dense.git && cd dense && ./install.sh
```

Copies `SKILL.md` to `~/.claude/skills/dense/`. Safe to re-run.

**Other agents (Codex, Cursor, …):** copy the body of `SKILL.md` into that agent's rules file (`AGENTS.md`, `.cursorrules`, etc.).

## Usage

| Say | Get |
|-----|-----|
| `/dense` or "be dense" | Default mode (full) |
| `/dense lite` | Substitution only, full sentences kept |
| `/dense full` | + implication and notation, arrow fragments allowed |
| `/dense max` | Tables/signatures/notation maximal, may replace sentences entirely |
| "stop dense" / "normal mode" | Back to normal |

Also auto-triggers when you ask for more precise, information-dense wording.

## Deletion vs substitution — orthogonal axes

[caveman](https://github.com/JuliusBrussee/caveman) compresses by **deletion**: drop articles, filler, hedging. Works, but past a point deletion erodes meaning — "make read write one atomic op" is short and vague (which op? what mechanism?).

dense compresses by **substitution**: the concept a sentence paraphrases usually has an exact name — *N+1 query*, *race condition*, *single source of truth*, *pure*, *O(N)*. Naming it replaces the whole explanation **and** removes ambiguity. dense never deletes words from the sentences it keeps — the two axes are independent, so you can run a deletion skill *on top of* dense if you want both.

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
