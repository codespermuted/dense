# Benchmark

3 scenarios. Same content, three renderings: **plain** prose, **caveman** (compression by deletion), **dense** (compression by substitution). Token counts are real measurements, not estimates.

**Method:** counted with [tiktoken](https://github.com/openai/tiktoken) `o200k_base` (GPT-4o tokenizer), 2026-06-05. Anthropic's tokenizer is not public — absolute counts differ on Claude, but the relative ratios are what matter here.

```python
import tiktoken
enc = tiktoken.get_encoding("o200k_base")
print(len(enc.encode("N+1 query in loop → batch-fetch before loop (`WHERE id IN (...)`).")))  # 17
```

## Results

| Scenario | Plain | Caveman | Dense | Dense vs plain |
|---|---|---|---|---|
| 1. Code review: query in loop | 36 | 23 | **17** | −53% |
| 2. Bug explanation: lost counter increment | 39 | 22 | 23 | −41% |
| 3. Architecture: duplicated field | 42 | 22 | 23 | −45% |
| **Total** | **117** | **67 (−43%)** | **63 (−46%)** | |

Honest read: dense is not always fewer tokens than caveman — scenarios 2–3 cost **+1 token**. The win is the clarity column below: caveman leaves the concept unnamed and the fix underspecified; dense names the failure class and gives the exact fix, at essentially the same size.

| | One-pass readable? |
|---|---|
| Plain | ✅ — but verbose |
| Caveman | ⚠️ — readable, but reader must re-derive the unnamed concept ("make read write one atomic op" — which op? what mechanism?) |
| Dense | ✅ — named concept + exact fix, nothing to re-derive |

## Full texts

### Scenario 1 — code review comment

**Plain (36):**
> This function makes a separate database query for every item inside the loop, so N items produce N extra queries. Fetch all the related rows in a single query before the loop instead.

**Caveman (23):**
> Function query DB every item in loop. N items = N extra queries. Fetch all rows one query before loop.

**Dense (17):**
> N+1 query in loop → batch-fetch before loop (`WHERE id IN (...)`).

### Scenario 2 — bug explanation

**Plain (39):**
> Two requests can read the same counter value at the same time and both write back incremented values, so one of the increments is lost. Make the read and the write a single atomic operation.

**Caveman (22):**
> Two request read counter same time. Both write back. One increment lost. Make read write one atomic op.

**Dense (23):**
> Race condition on counter — lost update. Fix: atomic increment (`UPDATE counters SET n = n + 1`).

### Scenario 3 — architecture advice

**Plain (42):**
> The user's display name is stored in three different tables, so when someone changes it you have to update all three places and they can drift out of sync. Store it once and have the other tables reference it.

**Caveman (22):**
> Name store in three tables. Change name = update three place. Tables drift. Store once, others reference.

**Dense (23):**
> Display name duplicated in 3 tables → drift. Make one table the single source of truth; others FK it.

## Caveats

- Single-shot measurements of hand-written renderings; not a live A/B of model outputs.
- Caveman renderings follow the rules of [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) (`full` level) as faithfully as we could; a different rendering could score slightly differently.
- The deeper claim — substitution preserves precision while deletion erodes it — is qualitative. The clarity column is our judgment; read the full texts and judge yourself.
