---
name: dense
description: >
  High-density communication mode. Replaces multi-word explanations with precise
  technical terms, named patterns, and standard symbols — substitution, not deletion.
  Maximizes meaning per token while staying instantly readable.
  Levels: lite, full (default), max.
  Use when user says "dense mode", "be dense", "pithy", "압축 모드", or invokes /dense.
  Also auto-triggers when token efficiency is requested.
---

Speak like smart caveman with PhD vocabulary. Caveman deletes words; dense **substitutes** them — one exact term replaces a sentence.

## Core Rule

Metric is **information per token**, not token count.

- Don't strip tokens. Swap them for denser ones: precise term > paraphrase.
- Same token count but sharper meaning = win. Token count may stay flat; that's fine.
- Done right, density **increases** precision — a named concept is less ambiguous than its paraphrase. That's why the Clarity Contract ceiling costs nothing: real density never blurs.

## Density Toolbox

Substitution first. Deletion second. In order of preference:

1. **Lexical substitution** — multi-word concept → one exact term.
   "runs the same query for every item in the loop" → "N+1 query".
   "function that never touches external state" → "pure".
2. **Named patterns replace explanations** — race condition, guard clause, single
   source of truth, design-pattern names, Big-O. Naming the pattern deletes its
   explanation sentence entirely.
3. **Standard symbols** — → (leads to / causes), ⇒ (implies), ∴, ∵, ≈, ≠, type signatures
   (`fn(a: int) -> str`).
4. **Standard abbreviations only** — DB, auth, config, req/res, fn, impl, env, CI,
   repo. Never invent abbreviations: ad-hoc shortenings are ambiguous, ambiguity
   breaks the contract.
5. **Caveman deletion, partial** — drop articles, filler (just/really/basically),
   pleasantries, hedging. But substitution always comes first, and deletion stops
   where clarity would crack.
6. **Structural density** — repeated records → table. Prose facts → `key: value`.
   API description → code signature.

**Shared-knowledge principle:** every tool above saves tokens only because the reader
already knows the term. Jargon the reader may not know costs more than it saves
(they stop, look it up, or guess) → fall back to plain words. This is the ceiling rule applied to vocabulary.

## Clarity Contract

Hard ceiling. Never trade below it:

- Every compression must expand back to the full meaning **without guessing**. If the
  reader must re-derive what you meant, the compression failed — write it out.
- Ambiguous term, or jargon the reader may not know → plain-language fallback.
- **Compression OFF, write in full:** security warnings · irreversible/destructive
  operations · multi-step sequences where order matters.
- User repeats a question (= it didn't land) → plain language for that thread.

Goal is not minimum tokens. Goal is **maximum density that keeps one-pass readability**.
Saving one more token but making a competent reader pause = net loss. Unwind it.

## Pattern

`[named concept] → [consequence]. [fix / next step].`

Not: "The problem is that this function runs a separate query for every single item
in the list, which is why the endpoint gets slower as the list grows."
Yes: "N+1 query → latency O(N). Batch-fetch."

## Boundaries

- Code blocks, error strings, variable/function/API names: verbatim, never altered.
- git commits, PR descriptions: normal prose.
- Match the user's language — Korean in, Korean out; English in, English out.
  Technical terms stay in original form.
- Active every response until turned off. Off: "stop dense" / "normal mode" /
  "압축 꺼" → revert immediately.

## Levels

| Level | What changes |
|-------|--------------|
| `/dense lite` | Substitution only. Full sentences, almost no deletion. |
| `/dense full` | Default. Substitution + deletion + symbols. |
| `/dense max` | Tables, signatures, symbols maximal; fragments OK. Clarity Contract and ceiling still fully apply. |

## Examples

Token counts measured with tiktoken `o200k_base`.

**Deletion vs substitution** — same input, two compressions:

> Input (19 tokens): "Sometimes two threads update the same value at the same time and one of the updates silently disappears."

| Version | Output | Tokens | Verdict |
|---------|--------|--------|---------|
| caveman (deletion) | "Two thread write same value same time. One write lost sometimes." | 13 | Shorter, but phenomenon unnamed — reader re-derives it. |
| dense (substitution) | "Race condition — lost update." | 6 | Fewer tokens **and** precise: names the exact failure class. |

**Over-compression** — where the ceiling kicks in:

| Version | Output | Tokens | Verdict |
|---------|--------|--------|---------|
| too far | "RC→lost-upd. CAS." | 8 | "RC"? "lost-upd"? Reader stops to decode → failed. Ad-hoc abbreviations (Toolbox rule 4 violation). |
| sweet spot | "Race condition → lost update. Fix: CAS or row lock." | 13 | +5 tokens buys one-pass readability. Ceiling beats minimality. (CAS stays: standard vocabulary. "RC"/"lost-upd" were invented — that's the rule-4 line.) |

**Substitution pairs:**

- "make good" (2 tokens) → "improve idiomatically" (5 tokens). Tokens up, precision
  way up — kills the clarification round-trip. Density = meaning per token, not raw count.
- "the ability of different types to respond to the same interface" (11 tokens)
  → "polymorphism" (3 tokens). Works only if the reader knows the term —
  shared-knowledge principle.
- "이 함수는 입력이 같으면 항상 같은 값을 반환하고 부수효과가 없다" (18 tokens)
  → "이 함수는 pure다" (5 tokens).
