# Language path for a symbolic algebra tutor: is "CL + Prolog first, then rewrite in Rust" right?

Scope notes for the report writer. Dates are as of 2026-10-31. Maintenance dates (`pushed`, npm publish, crates.io update) were read directly from the GitHub, npm and crates.io APIs on that date. Sources: [GitHub API](https://docs.github.com/en/rest/repos/repos), [npm registry](https://registry.npmjs.org/), [crates.io API](https://crates.io/). A `pushed` date counts any push, including bots and branches, so it shows the project is alive, not that a person is developing it.

Local evidence comes from the SymChess repo and a throwaway cost model. The model is at `C:/Users/adame/AppData/Local/Temp/claude/C--Users-adame-Class-ai/78617104-5ef9-4fbf-8fc7-bf4f3ff681bf/scratchpad/stepsearch.py` (session scratchpad, may not persist). It is labelled "local measurement" wherever used. The 2.9x and bit-identical figures come from the brief. No Rust source is in this repo (no `*.rs` files), so they were not re-verified.

## Verdict: what sequence should be followed, and what would change it?

### Takeaway
**Do not follow the plan as stated.** Keep its discipline (prove correctness before scaling, check one implementation against another) and drop its structure (a full engine in one language, then a copy-and-rewrite).

Recommended sequence:
1. Ship a browser-only shell with numeric equivalence checking and hand-authored solution paths, to test learning value before any engine exists.
2. Put the rules in a language-neutral S-expression DSL from the first day, with a language-neutral conformance corpus.
3. Write one small interpreter in Rust compiled to WASM.
4. Use SymPy offline as an independent oracle for rule soundness.
5. Keep Prolog and Lisp out of the shipped runtime.

Rust wins on **delivery, not speed**. Common Lisp's weakness here is not that it is slow. It has no production-ready path into a static web page, and static delivery is what removes hosting costs and student-data custody. TypeScript is a close second and should be chosen if the builder prefers one language across the UI and engine.

### Ranking of the options
| Rank | Path | Summary judgement |
|---|---|---|
| 1 | Data rules + Rust/WASM from the start, SymPy as CI oracle (a variant of c, without runtime Prolog) | No rewrite, static hosting, one binary for CLI, CI and browser |
| 2 | Data rules + TypeScript engine (not in the brief's list) | Lowest integration cost; weaker AST safety, and JS numbers need care with exact arithmetic |
| 3 | (b) Prolog alone on Trealla WASM | Most compact expression of rules, and real educational value; AC handling, debugging and JS interop are the costs |
| 4 | (a) CL + Prolog, then Rust | Works, but pays for two engines and needs a server until the second one ships |
| 5 | (c) Rust + embedded Prolog at runtime | Two runtimes and an immature binding for no tutoring gain |
| 6 | (d) CL only | Best REPL, but it hits the browser wall |
| 7 | (e) Python/SymPy as the runtime | Heavy in the browser; excellent as an offline oracle, poor as a pedagogical stepper |

### Strongest argument for the original plan
Exploration matters. The riskiest early decisions in an algebra tutor are representational: AC normal form, step granularity, how rationals are treated. Lisp is the cheapest place to change those decisions, and the builder has a working record with this exact workflow. The fix is a **time-boxed spike of two weeks at most** in CL that reads the same rule files and is then discarded. That keeps the benefit without a "prove the engine, then copy it" commitment. If the builder wants this for enjoyment or learning, that is a legitimate reason, but it should be stated as such and not presented as risk reduction.

### Evidence that should trigger a rewrite or a change of engine
Under the recommended path no rewrite is planned. If the builder does start in Lisp or TypeScript, move only on evidence such as:
- The p95 step check in a real browser on a mid-range school Chromebook exceeds about 300 ms on real student traces, after strategy-directed search and caching.
- The engine cannot be delivered without a server and the hosting constraint is at risk.
- Rule-set CI (soundness fuzzing across all rules) takes too long to run on every rule change.
- A class of bugs recurs that a type system would have stopped (malformed ASTs, unhandled node kinds).

Do **not** trigger a rewrite for a benchmark win, for elegance, or for faster search on inputs students never produce.

### What would change this verdict
- **A server is acceptable after all** (for example a school-hosted deployment): Lisp's main handicap largely disappears, and path (a) or (d) becomes defensible.
- **WECL/ECL WASM ships a stable release** with precompiled ASDF systems and tolerable size: CL becomes viable in the browser, but still loses on size unless that also improves.
- **The builder finds the rule semantics cannot be a closed DSL**, because guards need arbitrary computation: the neutral-data premise weakens, and Prolog-as-the-rule-language (b) becomes more attractive.
- **Mal-rule diagnosis at depth 3 or more turns out to be pedagogically essential** on long expressions: search cost becomes real and Rust's advantage over TS grows.
- **The builder is much faster in TS than Rust, or the Rust edit-compile loop proves painful for engine work**: pick rank 2.
- **Pilot data shows no learning gain from rule-level feedback beyond right/wrong**: stop building the engine at all.

### Cited Findings
- SymChess's bridge to Prolog is one long-lived `swipl` child process using SBCL-specific `sb-ext:run-program`, exchanging one line per message — `engine/src/prolog-bridge.lisp`, local repo.
- SymChess ran 20–125 ms per uncached position for Prolog (mean 85 ms including a one-off 250 ms process start), with zero Prolog calls inside the search tree — `docs/ARCHITECTURE.md` lines 522–525, local repo.
- Tracked code size today: 7,611 lines of Lisp and 2,523 lines of Prolog — local `git ls-files | wc -l`.

### Inferences
- A subprocess-over-pipes bridge cannot run in a browser tab, so SymChess's architecture does not transfer to the serverless goal even before language is considered.
- The bit-identical check transfers only if the tutor's rule ordering, match order and tie-breaks are specified. A shared corpus of expected traces is the equivalent artefact.
- A Lisp-to-Rust differential test proves the two implementations agree. It does not prove the mathematics is right, because the same author can write the same mistake twice. A rule's soundness has an independent oracle in a CAS, which chess move generation mostly did not need in the same way (perft tables played that role). This is the main reason the double implementation buys less in algebra than it did in chess.

### Gaps
- No direct evidence compares solo-developer productivity for this kind of system across CL, Rust and TS. The ranking of those costs is judgement, partly based on the builder's own history.

## Does a tutor need Rust's speed at all?

### Takeaway
No, not for ordinary step checks. Local measurement shows a one-step check costs under a millisecond even in CPython for typical school problems, and deployed CAS-backed tutors already run at about 70 ms per test when optimised. Tutor latency failures have historically been process startup rather than computation. Real cost can arise in one place: deep search for mal-rule diagnosis on long expressions. That is better fixed by not searching blindly.

### Cited Findings
- Interface limits: about 0.1 s feels instantaneous, about 1 s keeps the train of thought, about 10 s is the limit of attention — [NN/g](https://www.nngroup.com/videos/3-response-time-limits-interaction-design/). The thresholds are older than Nielsen and Miller's original table was more granular — [Feels Fast](https://feelsfast.vercel.app/concepts/canonical-thresholds).
- STACK, a deployed Moodle assessment system built on Maxima, measured per-test costs in 2024: answer tests took 1.30 s (GCL) to 2.01 s (SBCL) with an unoptimised setup, about 0.07 s with an optimised image, and about 0.007 s with a mature cache — [STACK docs](https://docs.stack-assessment.org/en/Installation/Optimising_Maxima/).
- In the same table optimised SBCL and GCL are on a par; the gain comes from a saved image and caching, not from changing Lisp — [STACK docs](https://docs.stack-assessment.org/en/Installation/Optimising_Maxima/).
- MaximaPool reports a shell call going from about 4 s to about 100 ms (about 200 ms with request overhead) by keeping processes warm. That image targets 2017–2020 STACK versions — [maximapool-docker](https://github.com/uni-halle/maximapool-docker/blob/develop/README.md).
- A Moodle user reported very slow STACK questions on default settings — [Moodle forum](https://moodle.org/mod/forum/discuss.php?d=414702).
- General AC matching is NP-complete, and hardness persists when each pattern variable occurs at most twice; linear-term AC matching is decidable in polynomial time, though counting solutions is #P-complete — [Kapur & Narendran](https://uio.no/studier/emner/matnat/ifi/nedlagte-emner/INF5160/v10/undervisningsmateriale/kapur.narendran87Matching_unification_and_complexity.pdf); [Complexity of matching problems](https://www.academia.edu/145203228/Complexity_of_matching_problems).
- Compiling many-to-one AC normalisation is reported as crucial for performance of algebraic programming languages — [ELAN-based paper](https://unpaywall.org/10.1007%2F3-540-58156-1_41).
- Khan Academy's KAS appears to compare expressions by evaluating them at chosen values, per a user's description rather than Khan's own docs. That can only claim equality to a degree of accuracy — [mathsteps issue #132](https://github.com/google/mathsteps/issues/132). A randomised numerical equivalence method is also published in the literature — [Nguyen et al., IJCAI 2013](https://mlanthology.org/ijcai/2013/nguyen2013ijcai-probabilistic).
- **Local measurement, CPython 3.11, exact `Fraction` arithmetic, flattened AC canonical form, exhaustive BFS over distinct states with five rule families:**

| Problem | Depth 1 | Depth 2 | Depth 3 | Depth 4 | Depth 6 |
|---|---|---|---|---|---|
| 2x+3=7 | 0.05 ms | 0.16 ms | 0.30 ms | 0.43 ms | 0.56 ms (24 states; exhausted) |
| 5x+3-2x=7+x-4 | 0.08 ms | 0.68 ms | 3.0 ms | 9.6 ms | 37 ms (903 states) |
| 3(x+2)+4=2(x-1)+5x | 0.06 ms | 0.29 ms | 1.4 ms | 3.3 ms | 14 ms (360 states) |
| 8+ term equation with 4 bracketed products | 0.24 ms | 3.0 ms | 23 ms | 131 ms | 2,545 ms (28,319 states) |

- Local measurement: numeric equivalence at 8 exact rational points took about 95 µs per check in CPython.
- Local arithmetic: a 3-variable naive AC pattern needs 120 ordered selections over 6 terms and 12,144 over 24 terms.

### Inferences
- The operation a tutor does most ("is B a legal step from A?") is an **equivalence test plus a depth-1 or depth-2 search from a known state**. That sits comfortably in budget in any language considered, including an interpreted one running 2x slower in WASM.
- Numeric equivalence is the first filter and answers "is it still true?" almost free. Rule search is needed only to name what the student did.
- What actually gets slow, in order of likelihood:
  - Mal-rule diagnosis: buggy rules multiply the branching factor, and the toy model has none of them. Depth 3+ on long expressions is where it would hurt.
  - Unbounded hint search: replace it with a strategy (as in IDEAS) rather than BFS.
  - AC matching with non-linear patterns over many terms: school patterns are small and sums are short, so a canonical sorted form plus small patterns keeps this polynomial in practice.
  - Polynomial factoring and rational simplification on large inputs, which students rarely produce.
- Long-expression worst cases are fixed better by design than by a 2.9x constant. At the 8-term problem each extra depth costs about 4x (depth 4 to 5 is 4.6x, 5 to 6 is 4.2x), so a 2.9x speedup buys less than one extra depth.
- Speed does matter in one place: **offline CI**, fuzzing every rule across millions of random instances. That favours a compiled engine modestly, but it is throughput for the developer, not latency for the student.
- The practical latency budget is about 100 ms for "instant" feedback and about 300 ms as a soft ceiling. These are judgements derived from the thresholds above.

### Gaps
- The toy model covers linear equations only and has no buggy rules, no fractions as first-class structure and no quadratics, so it is an order-of-magnitude estimate. Real rule guards and explanation building will add cost.
- Its numbers were measured on a desktop in CPython, not in WASM on a school laptop.
- I found no published latency figure for the IDEAS domain reasoners; the key paper was paywalled to my fetcher. I found no published step-check latency for Photomath, MathPapa or commercial tutors.
- I could not confirm from Maude sources how its AC matcher performs in practice.
- Numeric equivalence has known hazards (domain restrictions, division by zero at sampled points, branch cuts) that need handling. No source here quantifies them for school algebra.

## Where should the rules live?

### Takeaway
In a language-neutral S-expression DSL, as data, with a closed vocabulary of guards, a written matching semantics and a conformance corpus. This is the single most important decision, and it holds whichever language wins. Unlike chess, the rule set is the product and grows forever, so porting it would be a recurring cost. Neutral files alone are not enough: portability breaks at the matcher semantics, as Rubi shows.

### Cited Findings
- Rubi is the nearest precedent for a rule set as the product: 6,700+ rules ([arXiv](https://arxiv.org/pdf/1811.04892)), or over 7,000 ([CEUR paper](https://ceur-ws.org/Vol-3754/paper12.pdf)). Sources differ, and a SymPy GSoC report claims over 10,000 — [GSoC report](https://www.github.com/sympy/sympy/wiki/GSoC-2017-Report-Abdullah-Javed-Nesar:-Rule-based-Integrator).
- Rubi's rules are implemented in Mathematica's pattern-matching language, with human-readable PDFs and notebooks — [JOSS paper](https://www.theoj.org/joss-papers/joss.01073/10.21105.joss.01073.pdf).
- A SymPy port was built as a new module — [GSoC report](https://www.github.com/sympy/sympy/wiki/GSoC-2017-Report-Abdullah-Javed-Nesar:-Rule-based-Integrator). A later mailing-list post says that port seems abandoned — [sci.math.symbolic](https://groups.google.com/g/sci.math.symbolic/c/3LsPkL74tdw). That is one post and not a project statement.
- The same thread suggests that replacing patterns with if/then/else logic would make porting easier — [sci.math.symbolic](https://groups.google.com/g/sci.math.symbolic/c/3LsPkL74tdw).
- The IDEAS project separates rewrite rules and strategies, from which it derives feedback services — [Utrecht IDEAS project](https://www.uu.nl/en/research/software-systems/software-technology-for-learning-and-teaching/research-themes/the-ideas-project); [Heeren & Jeuring 2014](https://cs.ou.nl/members/bastiaan/HEE.html).
- MathJSON is an existing JSON form for expressions, used by Cortex Compute Engine, MIT licence — [compute-engine](https://github.com/cortex-js/compute-engine).
- Rust's Datalog macros compile rules into the program: Crepe rules sit inside a `crepe!` macro, with only facts supplied at runtime — [crepe](https://github.com/ekzhang/crepe). Ascent is likewise embedded via macros — [ascent](https://github.com/s-arash/ascent).

### Comparison of formats
| Format | Parsers across languages | Fit | Risk |
|---|---|---|---|
| **S-expression DSL (recommended)** | A reader is a very small job in any language; free in CL | Matches the AST directly, diffs well, easy to generate | No schema tooling unless built |
| Prolog fact base | Needs a Prolog term reader, including operators, unless restricted to canonical syntax | Free unification; the natural form if the engine is Prolog | Rule semantics drift into Prolog's own (variable handling, cut, evaluation order) |
| JSON / MathJSON | Universal | Good build output and tooling | Unpleasant to author by hand |
| Host-language macros (Rust `macro_rules`, Datalog macros) | None | Compile-time checks | Recompile on every rule change, and locks the rules into one language |
| Re-port by hand | n/a | None | Cost scales with rule count, indefinitely |

### Inferences
- Author in S-expressions and compile at build time to a validated JSON or binary table for the browser. Authors get readability, and the browser gets a fast load.
- A rule record should carry at least: id, pattern, replacement, guards from a closed list, explanation template, topic and prerequisite tags, whether it is a mal-rule with a misconception id, and positive and negative examples. Guards must not be arbitrary host code, or the data stops being portable.
- Rules as data removes Rust's main drawback for this product: the edit-compile cycle. Rule authors reload a file with no recompile. The interpreter core changes rarely, so most daily work never touches the Rust compiler.
- Conformance corpus: a JSONL file of `input, rule set version, expected trace`. Any future implementation must reproduce it exactly. This preserves the value of SymChess's bit-identical check at far lower cost, and it also makes a later rewrite cheap if one is ever justified.
- Rule-level property tests: for each sound rule, assert LHS equals RHS numerically and via SymPy across random instances that satisfy the guards. For each mal-rule, assert that it is unsound. Mal-rules must be labelled as such, which gives a useful check on their tagging.

### Gaps
- I could not confirm whether SymPy still ships or has removed its Rubi module; the release notes I found did not settle it.
- I found no published tutor project that keeps rules in a neutral format loaded by two implementations. The recommendation rests on Rubi by analogy and on the engineering reasoning above.

## Should Lisp remain at all? Comparing paths (a) to (e)

### Takeaway
Lisp should not remain in the product. It remains useful as an optional short spike. Prolog's real value in algebra is as a compact rule notation and a teaching tool, and it should not be a second runtime. SymPy belongs in CI, not in the browser.

### Cited Findings
- SymPy's in-browser route needs Pyodide. The Pyodide roadmap gives a 6.4 MB first load and 4–5 s of initialisation — [Pyodide roadmap](https://pyodide.org/en/314.0.5/_sources/project/roadmap.md). Release notes for 0.23 report 0.5–1.3 s load plus initialisation at 100 MBps uncached, and a x1.2–x2.0 load gain for packages including SymPy — [Pyodide 0.23](https://blog.pyodide.org/posts/0.23-release/). The two differ, and I found no absolute SymPy load figure.
- `mathsteps`, the best-known open step-by-step JS library: archived 2024-08-29, last npm release 0.2.0 from 2017-10-27, licence Apache-2.0 per npm — [GitHub](https://github.com/socraticorg/mathsteps); [npm](https://npmjs.com/package/mathsteps).
- PRESS, the Prolog Equation Solving System, solved symbolic equations in Prolog in 1982 using meta-level inference, treating algebra as object level and heuristic control as meta level. It was the solver for MECHO's high-school mechanics problems — [Sterling et al.](https://link.springer.com/chapter/10.1007/3-540-11607-9_13).
- IDEAS is written in Haskell and on Hackage, so a non-Prolog, non-Lisp functional language has served as a domain-reasoner platform — [IDEAS project](https://www.uu.nl/en/research/software-systems/software-technology-for-learning-and-teaching/research-themes/the-ideas-project).
- Mature Lisp CAS technology exists: STACK runs Maxima on GCL, CLISP or SBCL — [STACK docs](https://docs.stack-assessment.org/en/Installation/Optimising_Maxima/). It does so server-side.
- Licences and activity for engines that could be reused: SymPy active, pushed 2026-10-31 — [repo](https://github.com/sympy/sympy). Giac is GPL-3 — [Giac page](https://www-fourier.univ-grenoble-alpes.fr/~parisse/giac/xcasenie.html). Symbolica is active (3.0.2, 2026-10-30) but its licence was not confirmed; GitHub reports `NOASSERTION` and defers to symbolica.io — [repo](https://github.com/symbolica-dev/symbolica).

### Option assessment
| Option | Solo-dev cost | Library availability | Educational value (to the builder) | Browser story | Verdict |
|---|---|---|---|---|---|
| (a) CL + Prolog, then Rust | High: two runtimes, a bridge, then a port. Known workflow | CL ecosystem thin but adequate; rewrite needs Rust parser, bigints | High, but repeats what was learned on SymChess | None until Rust ships | Reject as default |
| (b) Prolog alone | Low code volume, higher debugging cost; AC needs a hand-built canonicaliser | Limited; no GUI, JS bridge via strings | High: rules read like the maths | Feasible on Trealla | Serious runner-up for prototype or learning |
| (c) Rust + Prolog at runtime | High: FFI or embedding, two languages in one artefact | Rust strong; bindings weak | Medium | Poor: see the next section | Reject the runtime pairing |
| (d) CL only | Lowest for backend alone | As in (a) | Medium | Blocked or needs a server | Reject unless a server is accepted |
| (e) Python/SymPy prototype, then a real engine | Lowest for equivalence checks | Best by far | Medium; teaches little about stepwise rules | Heavy | Adopt SymPy as an oracle only |
| Recommended: rules + Rust/WASM | Medium up front, then none for rewrites | Strong: parser, bigint, wasm-bindgen | High, and new to the builder at the engine level | Strong | Adopt |
| TS engine | Lowest integration cost | Strong in JS: Compute Engine, KAS | Lower | Native | Close second |

### Inferences
- SymPy solves a different problem. Its `simplify` answers what is true, not what step a learner took. It works well as the oracle and poorly as the stepper. That is my judgement of its design, not a cited claim.
- The strongest case for (b): unification and backtracking are the rule-search mechanism, every step is naturally a term, and proof traces map to explanations. PRESS shows the idea is decades old. Against it: plain unification is syntactic, so `a+b` does not unify with `b+a` without canonicalisation or a custom matcher, which removes some of the appeal.
- The strongest case against Rust from the start: premature rigidity while the representation is unsettled. Mitigate it by keeping the core small, about the term type, matcher, rule loader and tracer, and by the optional spike.
- The Lisp spike has a real but limited advantage: `read` parses the rule files directly. It is genuinely quick for a builder fluent in CL, and that advantage ends when the DSL has settled.
- Since Mathsteps is archived and frozen, it is useful as a reference for which steps to expose, not as a foundation.

### Gaps
- I did not assess Haskell or OCaml as candidates. IDEAS suggests Haskell works, but Haskell-to-WASM maturity was not researched here.
- No source compares maintenance burden across these paths for a solo developer.

## How well can each run in the browser?

### Takeaway
Rust/WASM and TypeScript are ready. Trealla is the best Prolog for the browser. SWI-Prolog WASM works and is actively packaged but is large and still described as proof-of-concept in its own Tinker app. Common Lisp is not production-ready in a browser: JSCL is a GPL subset, Valtan is alpha, and WECL has unstable APIs and a 10 MB runtime. A serverless tutor effectively rules Lisp out as the shipped runtime today.

### Cited Findings
| Runtime | Latest / activity | Licence | Size signal | Status |
|---|---|---|---|---|
| swipl-wasm (npm) | 8.2.6, 2026-10-31; repo pushed 2026-10-31 | BSD-2-Clause | 13.55 MB unpacked | Active; old `SWI-Prolog/swipl-wasm` repo archived |
| trealla (npm, trealla-js) | 0.30.1, 2026-07-22; repo pushed 2026-07-22; core pushed 2026-10-31 | MIT | 9.83 MB unpacked; about 250 KB gzipped wasm per author | Active |
| Scryer Prolog | crate 0.10.0, 2025-09-27; repo pushed 2026-10-22 | BSD-3-Clause | Not found | Basic WASM only |
| Tau Prolog (npm) | 0.3.4, 2022-08-03; repo pushed 2023-01-30 | BSD-3-Clause | 0.58 MB unpacked | Pure JS; no release in over 4 years |
| JSCL | repo pushed 2026-10-21 | GPL-3.0 | Not found | Subset, "far from complete" |
| Valtan | repo pushed 2025-12-19 | MIT per README | Not found | Alpha |
| WECL/ECL WASM | Talk at ELS 2026 | Not confirmed | About 10 MB | Not a release |
| wasm-bindgen | repo pushed 2026-10-30 | Apache-2.0 | n/a | Active under new organisation |

- SWI-Prolog WASM: no threads; async engines provide concurrency on one core; synchronous I/O remains problematic; latest wiki update 2025-02-28; public shell described as a toy — [SWI-Prolog Discourse wiki](https://swi-prolog.discourse.group/t/swi-prolog-in-the-browser-using-wasm/5650).
- SWI-Tinker's README says it is "about two times slower" than native, is primarily a proof-of-concept, and lacks many bundled libraries and multithreading — [SWI-Tinker](https://github.com/SWI-Prolog/tinker). **Conflict:** a search summary reported "over 10 times slower", and I could not trace it to a primary page. The README is the stronger source, but measure it on real rules.
- Trealla describes itself as having reached a stable state, MIT licensed, builds for WASI, usable from Go and JS — [Trealla](https://github.com/trealla-prolog/trealla). The WASM build used by trealla-js adds host-call interop that breaks pure WASI compatibility — [guregu/trealla](https://github.com/guregu/trealla).
- Trealla's size figures conflict: about 250 KB gzipped wasm per the author, whose article I could not date — [zenn.dev](https://zenn.dev/guregu/articles/b35a392e1fb8ff); a `trealla.js` of 4.57 MB in one packaged build — [unpkg](https://app.unpkg.com/trealla-multibundle@0.27.7/files/dist). The latter includes the runtime and is uncompressed, so they measure different things.
- Scryer's WASM build uses `--no-default-features`, and "none of the default features are currently supported" — [Scryer Prolog](https://github.com/mthom/scryer-prolog).
- JSCL says it "is and will be a subset of Common Lisp", is "far from complete", GPL-3.0 — [JSCL](https://github.com/jscl-project/jscl).
- Valtan says it is alpha and reports a 99.3% test pass rate — [Valtan](https://github.com/cxxxr/valtan).
- WECL (2025-08-21): about 10 MB runtime; "none of the described APIs" is stable; bug reports not accepted for now; no threading; JS/CL interop brittle and slow; cross-compiled files cannot be loaded; ASDF systems cannot be precompiled; browser compile produces unoptimised bytecode — [turtleware.eu](https://turtleware.eu/posts/Using-Common-Lisp-from-inside-the-Browser.html). The port was NLnet funded — [ECL announcement](https://ecl.common-lisp.dev/posts/Web-ECL-Grant-Announcement.html) — and continued at ELS 2026 — [ELS 2026](https://european-lisp-symposium.org/2026/index.html).
- FriCAS ran in a browser through CheerpX x86 emulation with about a minute of load time — [fricas-devel](https://groups.google.com/g/fricas-devel/c/wnbrgl9t_wA).
- Giac JS build: about 12 MB; at least 2x slower than native and over 15x slower on some workloads; GPL3. The page is several years old — [Giac page](https://www-fourier.univ-grenoble-alpes.fr/~parisse/giac/xcasenie.html).
- WASM vs native (2019 browsers, C/C++ SPEC workloads): 45–55% slower on average, peaks of 2.08x–2.5x — [Jangda et al.](https://usenix.org/conference/atc19/presentation/jangda).
- The rustwasm GitHub organisation was sunset in 2025 and wasm-bindgen moved to its own organisation — [Rust blog](https://blog.rust-lang.org/inside-rust/2025/07/21/sunsetting-the-rustwasm-github-org). Reports on wasm-pack conflict: one forum post says transferred, another says archived — [Rust forum](https://users.rust-lang.org/t/future-of-rust-wasm/133089). The API shows `drager/wasm-pack` pushed 2026-05-11 with 0 stars, which is ambiguous.
- Cloudflare Pages free plan: 25 MiB per asset, 20,000 files, 500 builds per month, no bandwidth limit listed on that page — [Cloudflare docs](https://developers.cloudflare.com/pages/platform/limits/).

### Inferences
- Applying a 2x WASM penalty to the toy model's numbers still fits the budget for depth 1–2. WASM's overhead is not a constraint for this workload.
- All the candidates fit under Cloudflare's 25 MiB asset limit, so free hosting does not separate them. **First-load size on school networks** does. A compact Rust engine plus a rules table should beat a 10 MB Lisp runtime by a wide margin, though the Rust size is unmeasured.
- Depend on `wasm-bindgen` directly rather than on `wasm-pack`, since the former's maintenance is clearer.
- Serverless does not by itself ensure privacy; analytics, CDNs and error reporting can still leak data. Self-host fonts and scripts on the same origin.
- Run the engine in a Web Worker so a slow search cannot freeze typing. That also bounds a runaway search with a hard timeout, mirroring SymChess's failure policy that the symbolic layer may never stall the core experience.

### Gaps
- I found **no** SBCL-to-WASM effort in the sources I reached. That is not evidence that none exists.
- Compressed transfer sizes are unmeasured for swipl-wasm, trealla and a Rust engine; npm unpacked size overstates transfer and may include several build variants. I did not download the packages to measure them.
- The swipl-wasm version number is the npm package's own. I did not map it to a SWI-Prolog release.
- The 2019 WASM study is old and not Rust-specific.
- The ECL WASM licence and a dated ECL release were not confirmed. The January and March 2026 Discourse threads on SWI WASM could not be read.

## Connecting Lisp and Rust to Prolog, and Rust rule/Datalog alternatives

### Takeaway
The bridges are the weakest part of the plan. Lisp-to-Prolog is effectively subprocess-based, which is fine on a server and impossible in a tab. `swipl` for Rust is stale and native only. Embedded Scryer is the only live Rust-native route, and its WASM build is limited. Rust's Datalog crates do not suit a growing rule set loaded as data. egg is an interesting offline tool, but not a tutor runtime.

### Cited Findings
- **cl-prolog2** (MIT/LLGPL): common interface to ISO Prologs, default backend SWI. It writes a Prolog file and invokes the interpreter, depends on `external-program`, version 0.1, last upstream update about three years ago per an aggregator — [Quickdocs](https://quickdocs.org/cl-prolog2); [relatedrepos](https://relatedrepos.com/gh/cl-model-languages/cl-prolog2).
- **SWI-Prolog MQI**: runs a local Prolog process, exchanging JSON over TCP or Unix sockets, and is designed for embedding from nearly any language. Python's `swiplserver` is the named client — [SWI-Prolog manual](https://www.swi-prolog.org/pldoc/man?section=mqi-overview).
- **swipl-rs**: Rust bindings aimed at native SWI-Prolog packs; plans list a better API for calling into Prolog and async integration as unfinished. Crate `swipl` 0.3.16 and repo both last updated 2024-02-20 — [swipl-rs](https://github.com/terminusdb-labs/swipl-rs); [crates.io](https://crates.io/crates/swipl).
- **Scryer as a library**: `MachineBuilder`, `load_module_string` and `run_query` exist in the 0.10.0 source, with `LeafAnswer` results — [docs.rs source](https://docs.rs/crate/scryer-prolog/latest/source/src/machine/lib_machine/tests.rs). The README warns that the crates.io release "can be significantly behind" git, and recommends recent stable Rust — [Scryer Prolog](https://github.com/mthom/scryer-prolog). Phase 2 items including the compacting GC are in progress — [Scryer Prolog](https://github.com/mthom/scryer-prolog).
- **Ascent**: Datalog-like, macros, lattices, stratified negation, `wasm-bindgen` feature; MIT; 0.8.1 from 2026-08-29 — [ascent](https://github.com/s-arash/ascent).
- **Crepe**: Datalog compiler as a procedural macro; rules in the macro, only facts at runtime; Apache-2.0; 0.2.0 from 2025-12-14 — [crepe](https://github.com/ekzhang/crepe).
- **Datafrog**: lightweight engine with no runtime and no parser, where rules are hand-written Rust joins; Apache-2.0; 2.0.1 from 2026-10-12 — [datafrog](https://github.com/rust-lang/datafrog).
- **CozoDB**: last push 2024-12-04, MPL-2.0 — [cozo](https://github.com/cozodb/cozo).
- **egg**: e-graph library, MIT, 0.11.0 from 2025-12-04 — [egg](https://docs.rs/crate/egg/0.9.3/source/README.md). It can produce a flat sequence of intermediate terms annotated with the rule used; the docs do not promise shortest paths — [egg Explanation](https://docs.rs/egg/latest/egg/struct.Explanation.html).
- **egglog**: 3.0.0 from 2026-08-19, MIT, a Datalog-based approach to equality saturation — [egg README](https://docs.rs/crate/egg/0.9.3/source/README.md); [crates.io](https://crates.io/crates/egglog).
- **Oatlog** beats egglog on small e-graphs, by over 100x per its thesis, and the EGRAPHS 2025 abstract states this more conservatively for up to about 10^5 e-nodes — [Chalmers thesis](https://odr.chalmers.se/server/api/core/bitstreams/f1b20a28-9a81-4b43-a176-9bbb7949aef1/content); [EGRAPHS 2025](https://pldi25.sigplan.org/details/egraphs-2025-papers/8/Oatlog-A-performant-ahead-of-time-compiled-e-graph-engine).

### Inferences
- If a Prolog is ever needed in a Rust build, Scryer embedded is the option to evaluate. Pin a git revision and expect API churn. Do not adopt it to get "explanations", which a rule trace already provides.
- Macro-based Datalog conflicts with rules as data because new rules need recompiling. Datalog is also a poor natural fit for rewriting, which constructs new terms; datafrog would mean hand-writing joins.
- A small custom matcher over a canonical AST is likely the simplest engine. For school algebra this is a few hundred lines of core logic, a judgement rather than a measured figure.
- e-graphs find **some** equality proof, which is the wrong objective for a tutor. A student needs the conventional step sequence, not the shortest or arbitrary path. egg could help offline: finding gaps where two forms are equal but the rule set cannot connect them, or testing rule-set completeness.

### Gaps
- `swipl-rs` licence not shown on the page, and the API returned null.
- I found no maintained in-process CL-to-SWI binding. A CFFI binding is plausible, but I found no current library, and this search was not exhaustive.
- egg and egglog on `wasm32` are not confirmed here. AC-specific benchmark data for egg was not found.

## What frontend pieces fit, and what are the licences?

### Takeaway
MathLive for input, KaTeX for fast display (with MathML), MathJax only where its accessibility tools are needed, and MathCAT or SRE as speech options. Every piece has a permissive licence and all are actively maintained. Mathsteps is frozen. Cortex Compute Engine and Khan's KAS are useful as fast, reference-level parsers or checkers. Independent accessibility testing of math *input* remains the main unknown.

### Cited Findings
| Piece | Role | Licence | Latest | Unpacked size |
|---|---|---|---|---|
| [MathLive](https://github.com/arnog/mathlive) | Math input web component | MIT | 0.111.4, 2026-10-31 | 5.78 MB |
| [KaTeX](https://github.com/KaTeX/KaTeX) | Fast display | MIT | 0.19.1, 2026-10-23 | 4.05 MB |
| [MathJax](https://github.com/mathjax/MathJax-src) | Display, accessibility | Apache-2.0 | 4.1.3, 2026-07-03 | 19.97 MB |
| [Compute Engine](https://github.com/cortex-js/compute-engine) | LaTeX to MathJSON, simplify, solve | MIT | 0.175.0, 2026-10-31 | 26.33 MB |
| [Speech Rule Engine](https://github.com/Speech-Rule-Engine/speech-rule-engine) | Math speech | Apache-2.0 | 4.1.5, 2026-10-26 | 6.34 MB |
| [MathCAT](https://github.com/daisy/MathCAT) | Speech and braille from MathML | MIT | pushed 2026-10-31 | Not found |
| [Khan Perseus](https://github.com/Khan/perseus) (KAS) | Exercise framework and CAS | MIT | pushed 2026-10-30 | Not found |
| [Mathsteps](https://github.com/socraticorg/mathsteps) | Step solver | Apache-2.0 per npm | 0.2.0, 2017; archived | Not found |
| [nerdamer](https://npmjs.com/package/nerdamer) | JS CAS | Apache-2.0 per npm | 2.0.0, 2026-10-02 | 3.09 MB |
| [Algebrite](https://npmjs.com/package/algebrite) | JS CAS | MIT per npm | 1.4.0, 2021-04-14 | 2.52 MB |

- MathLive claims to be screen-reader friendly with math-to-speech and ARIA labels, with virtual keyboards and MathML import and export; releases are semi-annual majors plus patches — [MathLive](https://github.com/arnog/mathlive).
- KaTeX's default `htmlAndMathml` output adds MathML for accessibility — [KaTeX options](https://katex.org/docs/options).
- MathJax 4 enables speech and the expression explorer by default, and supports braille through Nemeth or Euro Braille — [MathJax docs](https://docs.mathjax.org/en/latest/basic/accessibility.html).
- MathCAT is a speech and braille engine reading MathML. JAWS 2024 used it through an Early Adopter Program — [MathCAT docs](https://docs.rs/crate/mathcat/0.6.8-rc.2/source/docs/index.md); [DAISY](https://daisy.org/news-events/articles/introducing-the-mathcat-initiative/).
- KAS compares expressions and equations from text or LaTeX with `KAS.compare` — [KAS README](https://unpkg.com/@khanacademy/kas@2.1.0/README.md). The standalone `Khan/KAS` repo was archived and last pushed in 2021, so use the version published from Perseus — GitHub API, [Khan/KAS](https://github.com/Khan/KAS).

### Inferences
- MathLive's output is the natural input to the engine's own parser. The engine should own parsing into its AST and not depend on Compute Engine's normalisation, because a tutor must preserve what the student actually wrote. Auto-simplifying `2+3` to `5` before checking would erase the step.
- MathCAT being a Rust crate is a small added point for a Rust path, but it is not decisive.
- At 26 MB unpacked, Compute Engine may be heavier than a custom parser. Measure a tree-shaken bundle first.
- MathLive's speech is a maintainer claim. Treat it as unverified until tested by hand with NVDA and VoiceOver on real input tasks.

### Gaps
- I found no independent WCAG audit of MathLive or any other math input editor. No source confirms MathLive uses MathCAT.
- Gzipped bundle sizes are unmeasured; the sizes above are npm unpacked and include sources and fonts.

## What is the cheapest route to a useful first version, and what milestones justify further investment?

### Takeaway
Test the riskiest assumption first. That assumption is whether step-level feedback helps learners, not whether the engine works. Example-traced problems plus numeric equivalence can be live on free static hosting in weeks, before a rule engine exists. Then grow rules as data against a corpus and an independent oracle. Treat real student logs as the gate for every later investment.

### Cited Findings
- Example-tracing tutors are built by demonstrating solutions rather than programming — [Aleven et al. 2009](https://learnlab.org/wp-content/uploads/2025/07/AlevenMcLarenSewallKoedinger2009.pdf).
- They are estimated to cut development cost by a factor of 4–8 against historical ITS estimates, a range a search summary says was repeated in a 2016 IJAIED follow-up, which I did not open — [Aleven et al. 2009](https://learnlab.org/wp-content/uploads/2025/07/AlevenMcLarenSewallKoedinger2009.pdf); [IJAIED article page](https://content.iospress.com/articles/international-journal-of-artificial-intelligence-in-education/jai19-2-02).
- One source cites 200–300 hours of development per hour of instruction for model-tracing authoring, as a secondary citation — [Apprentice Tutor Builder](https://ar5iv.labs.arxiv.org/html/2404.07883).
- Numeric comparison in the style of KAS is available as an MIT library — [KAS README](https://unpkg.com/@khanacademy/kas@2.1.0/README.md).

### Recommended milestones
The timings are judgement estimates for one developer part-time.

| # | Milestone | Proves | Exit gate | Estimate |
|---|---|---|---|---|
| M0 | Static page: MathLive input, KaTeX display, numeric equivalence, in a worker | Delivery and input UX on a Chromebook and a phone | Students can enter steps; check under 50 ms; no server | 1–2 weeks |
| M1 | 20–30 linear equations with hand-authored solution paths and hints | Whether step feedback helps at all | 5–10 learners complete sets; local log export shows hints used | 2–3 weeks |
| M2 | Rule DSL spec, 30–40 sound rules, corpus, SymPy CI oracle | Format and semantics | Every rule fuzzed; semantics document written | 3–4 weeks |
| M2a (optional) | Time-boxed CL spike reading the same files | Representation choices | Two weeks at most, then discard | 2 weeks max |
| M3 | Rust/WASM interpreter replaces hand paths for linear equations | Engine correctness | Reproduces corpus; agrees with SymPy; p95 under 100 ms in a browser | 4–6 weeks |
| M4 | 15–25 mal-rules from real M1 logs, not from guesses | Diagnosis value | Labelled traces: precision and recall per misconception; false-accusation rate tracked | 4–6 weeks |
| M5 | Small comparison study, right/wrong against rule-level feedback | Learning value | Pre/post gain, even if underpowered | School-dependent |
| M6 | New domains (quadratics, fractions, factoring) | Rule-growth economics | Cost per added rule stays flat; no engine changes for most domains | Ongoing |

### Inferences
- M1 needs no engine, which is the point. If nothing is learned from it, the language debate is moot.
- A wrong correction is worse than no correction: telling a student a true step is wrong damages trust. Soundness of acceptance should therefore be a release gate. On any disagreement between rule search and equivalence, the tutor must treat the step as mathematically valid and say it cannot name the method, rather than mark it wrong.
- Correctness proof in order of strength: unit examples, then corpus, then property fuzz with SymPy, then replay of real logs. Replay of real logs catches what the author never imagined, and becomes possible only after M1.
- Rule growth is the economic metric to watch. If each new topic requires changes to the interpreter, the DSL has failed and should be fixed before more content is added.
- Log storage stays compatible with privacy if logs live in the browser and are exported voluntarily.

### Gaps
- Effect sizes for step-level feedback and for mal-rule feedback are outside this note's scope and were not researched here. They belong with the learning-science notes.
- Example-tracing's hours-per-tutor figure was not found. The 4–8x estimate compares against historical numbers rather than a controlled comparison, and it comes from the authoring tool's own developers.
- The milestone durations have no external source.
