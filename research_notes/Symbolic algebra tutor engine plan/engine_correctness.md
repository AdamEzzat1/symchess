# Symbolic algebra tutor engine: core design and correctness story

Status: current to 31 October 2026. "Local experiment" means something I ran on this machine this session: SBCL 2.6.9, rustc 1.97.1, Python 3.11.3, SymPy 1.14.0. Lean, Maxima and Z3 are not installed here, so nothing about them was run. Text marked "(background)" is from my own knowledge and was not sourced this session; it needs a check before it is relied on. Licence notes are not legal advice.

## Recommended core design and strongest correctness story (overall objective)

### Takeaway
Keep three things separate: an as-typed tree (what the student wrote), a canonical exact form (what it means, with its domain), and named rules (how one line becomes the next). Decide validity semantically in a decidable fragment, not by searching rewrites. The strongest achievable claim is: "inside a stated fragment, the verdict comes from a decision procedure; each named rule has a machine-checked soundness theorem; two implementations agree byte for byte; independent CAS and solver tools agree on every edge of a reachable-state graph." Whole-system correctness, pedagogical correctness and anything beyond the fragment cannot be proved.

### Cited Findings
- Line-by-line "reasoning by equivalence" is an established tutor model, and STACK checks it with Maxima, but its scope is basic single-variable polynomials, very simple inequalities and simple simultaneous equations — [STACK equivalence reasoning docs](https://docs.stack-assessment.org/en/Specialist_tools/Equivalence_reasoning/).
- STACK states that "any expressions which are equivalent are considered to be a legitimate step" and calls the lack of a step concept "not entirely satisfactory" — [STACK docs](https://docs.stack-assessment.org/en/Specialist_tools/Equivalence_reasoning/).
- The Ideas framework (Heeren, Jeuring) supplies the other half: a domain description, rewrite rules, strategies and buggy rules, with services such as `findbuggyrules` — [Heeren and Jeuring tech report](https://ics-archive.science.uu.nl/research/techreps/repo/CS-2012/2012-011.pdf); [Ideas BasicServices](https://hackage.haskell.org/package/ideas-1.6/docs/Ideas-Service-BasicServices.html).
- The "sceptic's approach" treats the CAS as an untrusted tool and checks its results in a proof assistant — [Harrison and Théry](https://www.cl.cam.ac.uk/~jrh13/papers/cas.html).
- I found no source describing an algebra tutor that checks student steps with Lean or e-graphs — search result, [closest technique: guided equality saturation](https://pure.uva.nl/ws/files/161081553/Guided_Equality_Saturation.pdf).

### Inferences
Recommended verdict pipeline for a student step, line A to line B:
1. Parse to the as-typed tree, without automatic evaluation.
2. Compute the canonical form and domain of each line.
3. Semantic verdict, one of: `EQUIVALENT`, `GAINS {roots}`, `LOSES {roots}`, `UNRELATED`, or `OUT_OF_FRAGMENT` (never a guess).
4. Syntactic attribution: search the bounded named-rule graph for a path from A to B, labelling it as one step, several steps or a teleport.
5. Buggy-rule match, to name the misconception.

Steps 3 and 4 answer different questions. Step 3 asks whether the step is true. Step 4 asks whether it is a recognised step. STACK has step 3 without step 4, and Ideas is centred on step 4.

Correctness ladder, strongest first:

| Tier | Claim | Evidence | Scope |
|---|---|---|---|
| A | Verdict is decided, not heuristic | Canonical form or real-root decision procedure | Fragment only |
| B | Each named rule is sound | One Lean theorem per rule schema | Rule library |
| C | This worked solution is correct | Generated Lean file checked by the kernel | Golden corpus, in CI |
| D | Implementations agree | Byte-identical serialisations and digests, Common Lisp vs Rust | Every test run |
| E | Independent tools agree | SymPy, Maxima, Z3 on each edge | Sampled and exhaustive small graphs |
| F | No obvious bugs | Property, metamorphic and mutation tests | Statistical |

What cannot be proved:
- Equivalence for arbitrary expressions (Richardson), so `OUT_OF_FRAGMENT` must be a real outcome.
- That the rule set is complete. Tarski's high school problem shows a natural axiom list can miss true identities.
- That the Lean theorem statement says what the student meant. Parser and printer fidelity sits outside any kernel check.
- That a valid step is a good step for this learner, or that the misconception label is right.
- That a golden count is "true". Perft has published values and frozen rules; algebra has neither.
- That the compiler, SBCL, GMP, the Lean kernel or the hardware are correct. These stay in the trusted base.

### Gaps
- No published evaluation compares semantic-first with rule-first checking for student step feedback. This design is my synthesis, not an established result.

## What is the right expression representation and canonical form?

### Takeaway
Use two representations and keep them apart. An ordered, unsimplified tree preserves the student's form. A canonical sparse polynomial or rational-function form over exact rationals, plus an explicit domain, carries meaning. Maxima's general-versus-CRE split is the closest precedent. Hash-consing is an optional speed-up and must never influence order or output.

### Cited Findings
- SymPy has no subtraction or division class: `x - y` is `Add(x, Mul(-1, y))` and `x/y` is `Mul(x, Pow(y, -1))` — [SymPy manipulation tutorial](https://docs.sympy.org/latest/tutorials/intro-tutorial/manipulation.html).
- SymPy `Add` and `Mul` constructors evaluate automatically (`Add(x, x)` becomes `Mul(2, x)`); `evaluate=False` does not stop later evaluation; args are stored in a consistent but arbitrary order — [SymPy tutorial](https://docs.sympy.org/latest/tutorials/intro-tutorial/manipulation.html).
- Maxima stores polynomials in general form or as Canonical Rational Expressions (CRE), a standard form used by `factor` and `ratsimp` — [Maxima polynomials manual](https://maxima.sourceforge.io/docs/manual/maxima_79.html).
- A CRE is a ratio of multivariate polynomials, tagged `((MRAT SIMP value-list name-list) numerator . denominator)`; CRE is contagious across basic arithmetic, and most other operations convert back to general form. This comes from a 2005 mailing-list post, so check it against current source — [Maxima list, 2005](https://maxima.sourceforge.io/ext/list_archives/2005/msg01480.html).
- Symbolica uses a compact linear format rather than a tree, with normalisation per atom. Both `(x+1)^2` and `1+2x+x^2` are normal forms, so its normal form is not a unique expanded form — [Symbolica expressions docs](https://symbolica.io/docs/guide/expressions.html).
- GiNaC stores sum and product terms sorted by hash, so the canonical form "might change from run to run"; its developers regard this as not a bug — [GiNaC-devel](https://www.ginac.de/pipermail/ginac-devel/2012-January/001972.html).
- An e-graph represents a congruence relation over many expressions, so it holds a set of equal forms rather than one canonical form — [egg paper](https://arxiv.org/abs/2004.03082).
- Hash-consing shares structurally equal values, and the claim is that it can speed fundamental operations by several orders of magnitude when sharing is maximal — [Filliâtre and Conchon](https://gallium.inria.fr/ml2006/accepted/5.html).
- JuliaSymbolics reports hash-consing cut memory by up to 2 times and sped computations by up to 3.2 times; that paper says true hash-consing is generally lacking in SymEngine, SymPy and Maxima — [arXiv 2509.20534](https://arxiv.org/pdf/2509.20534).
- Local experiment: SymPy reduced `x/x` to `1` at construction, and `sympify('2+3*x+x', evaluate=False)` printed `x + 3*x + 2`, so even unevaluated input does not keep the typed order.

### Inferences
- A SymPy-style core is wrong for a tutor. Automatic evaluation destroys what the student wrote, and `x/x → 1` erases a domain restriction before any rule runs.
- As-typed tree: ordered nodes that keep `Sub`, `Neg`, `Div`, explicit parentheses and rational literals, with no constructor simplification.
- Canonical form: map from monomial (sorted variable and exponent list) to exact rational coefficient, held in a sorted structure. For fractions, a numerator and denominator pair with gcd cancelled, a positive leading denominator coefficient, plus a separate domain record. Formal cancellation must add the excluded points to that record rather than lose them.
- Polynomial expansion is canonical for ℚ[x₁..xₙ] (background). So `(x+1)^2` and `x^2+2x+1` share one canonical form even though they are different as-typed trees. That is what the tutor needs: the tree distinguishes them, and the canonical form identifies them.
- Radicals: for numeric radicals, treat reduced square-free `√n` as generators and use linear independence over ℚ (background). For `√(expression)`, introduce an atom with its side conditions. Treating radicals as opaque atoms is sound but incomplete.
- Define one canonical byte serialisation, for example `(add (mul 2/1 x) 3/1)`, with every rational as `n/d` and `d>0`, and hash those bytes with a language-independent hash such as FNV-1a or SHA-256. This is the algebra equivalent of a position hash.
- Hash-cons ids depend on insertion order, so use them only as private cache keys. Never sort by them; GiNaC shows the failure mode.
- School expressions are tiny, so hash-consing is unlikely to matter for a live step check. It may help bounded graph search. Add it only after measuring.

### Gaps
- I found no source confirming whether Symbolica hash-conses. Maxima's current MRAT layout was not checked against source.

## How do term rewriting, AC matching, confluence, termination and e-graphs apply?

### Takeaway
Use rewriting for naming and explaining steps, not for deciding truth. Handle commutativity and associativity by flattening and sorting, and matching on n-ary nodes with a fixed enumeration order. Global confluence is then unnecessary, because the canonical form gives a confluent semantics by construction. E-graphs are a good offline tool for rule discovery and path-finding, and a poor core for a tutor because of conditional rules and AC blow-up.

### Cited Findings
- AC matching is NP-complete, and commutative-only and associative-only matching are NP-complete too — [Benanav, Kapur, Narendran](https://dx.doi.org/10.1007/3-540-15976-2_22).
- If each variable occurs at most once in the pattern, AC matching has an upper bound of O(|s|·|t|³) — [Benanav et al., via Complexity of matching problems](https://www.academia.edu/125811022/Complexity_of_matching_problems).
- Newman's lemma: a terminating system is confluent if and only if it is locally confluent. A terminating TRS is confluent if and only if all critical pairs are joinable — [Newman's lemma](https://en.wikipedia.org/wiki/Newman%27s_lemma); [critical pair](https://static.hlt.bme.hu/semantics/external/pages/újraíró_szabály/en.wikipedia.org/wiki/Critical_pair_(logic).html).
- Knuth-Bendix completion is a semi-decision procedure that depends on a reduction ordering and may run forever — [Knuth-Bendix](https://www.wikiwand.com/en/articles/Knuth%E2%80%93Bendix_algorithm).
- CeTA certifies termination and confluence proofs. Its soundness rests on the Isabelle library IsaFoR, and it is used in the Confluence Competition (CeTA 3.9 in 2026) — [CeTA paper](https://arxiv.org/pdf/1505.01337); [CoCo 2026 CeTA](https://project-coco.uibk.ac.at/2026/participants/papers/CeTA.pdf).
- Lean's `grind` ring solver treats polynomials as rewrite rules and uses superposition to maintain confluence, which is completion applied to algebra — [Lean reference](https://lean-lang.org/doc/reference/latest/The--grind--tactic/Algebraic-Solver-_LPAR_Commutative-Rings___-Fields_RPAR_/).
- egg contributes rebuilding (amortised invariant restoration) and e-class analyses (domain facts attached to classes) — [egg paper](https://arxiv.org/abs/2004.03082).
- egg explanations yield a sequence of terms in which each step carries one rewrite annotation, with `Rewrite=>` or `Rewrite<=` direction, or a shared tree form. The docs do not say they are minimal — [egg explanations tutorial](https://docs.rs/egg/latest/egg/tutorials/_03_explanations/index.html).
- Herbie's rewrite rules were known to be unsound, causing numerous past bugs. The canonical example is `x/x → 1`. Simply removing them made Herbie useless on much of its benchmark suite, so it validated results and discarded the unsound ones — [Better Together](https://arxiv.org/pdf/2304.04332).
- egglog's interval analysis enabled sound guarded rules, produced no unsound programs, cut runtime from 81.91 to 73.91 minutes and found a more accurate program in 104 cases, but it does not cover all harder cases — [Better Together](https://arxiv.org/pdf/2304.04332).
- A guarded rule in egglog has the form `(rewrite (Div x x) (Num one) :when ((non-zero x)))` — [egglog tutorial](https://egraphs-good.github.io/egglog-tutorial/03-analysis.html).
- For a sum of n variables, plain equality saturation gives a saturated e-graph with exponentially many e-nodes and e-classes — [Rosin, Ullrich, Hack, EGRAPHS 2026](https://compilers.cs.uni-saarland.de/papers/ullrich_egraphs2026-paper17.pdf).
- Saturation is often impossible because some rules generate an infinite e-graph — [E-graph](https://en.wikipedia.org/wiki/E-graph).
- Ruler uses equality saturation to infer rewrite rules automatically — [egraphs-good](https://egraphs-good.github.io/).
- egg's default scheduler is BackOff, which bans rules that grow the graph too fast — [Better Together](https://arxiv.org/pdf/2304.04332); [egglog scheduling tutorial](https://egglog-python.readthedocs.io/latest/_sources/tutorials/tut_4_scheduling.py.txt).
- egg's Cargo.toml has a `deterministic` feature with the comment "forces the use of indexmaps over hashmaps" — [egg Cargo.toml](https://github.com/egraphs-good/egg/blob/main/Cargo.toml) (read through the GitHub API this session).

### Inferences
Two rule sets, with different obligations:

| Rule set | Direction | Needs termination | Needs confluence | Used for |
|---|---|---|---|---|
| Normaliser | One way | Yes, by a measure | Not as a TRS; agreement with the canonical form is tested | Model solutions |
| Recogniser | Both ways | No, depth-bounded | No | Naming student steps |
| Buggy rules | One way, unsound by design | No | No | Misconception labels; never used to accept a step |

- NP-completeness of AC matching should not drive the design. Patterns can be kept linear or nearly so, and school expressions are small. Still set an explicit match budget.
- Fix a total order on subterms and a fixed enumeration: pre-order positions, then lexicographic index subsets for n-ary matches. Determinism then comes from specification, not from a data structure.
- Prove termination of the normaliser with a simple decreasing measure, and check it at run time with a step cap that fails loudly.
- Confluence still has value as a test: applying normaliser rules in any random order must reach the same canonical bytes. CeTA-grade certification is overkill here, partly because AC rules with side conditions fall outside the simple setting (my judgement).
- E-graphs are risky as a validity decider for four reasons:
  - Merging is global, so a conditional fact like `x/x = 1` poisons every context.
  - Failure to merge proves nothing.
  - AC rules explode.
  - Canonical forms already decide the fragment completely and faster.
- E-graphs are useful for three things:
  - Offline rule mining and rule-set gap analysis, in the Ruler style.
  - Finding a named-rule path between two lines the student has joined with a large step, since the explanation format maps directly onto "you used these rules".
  - Hint extraction, by shortest explanation under a pedagogical cost function.
- Any e-graph use should be a development tool in Rust with `deterministic` on, with outputs cached into static data. I found no Common Lisp e-graph, which would otherwise break the two-implementation story.

### Gaps
- Eker's AC matching work and Maude did not surface. Undecidability of termination for general TRSs is background only. The exact AC e-graph growth rate was not confirmed. No published tutor using e-graphs was found, so the path-finding use is untested. egg's determinism was not tested, only the feature flag read.

## How do you decide step validity, and what fragment is decidable?

### Takeaway
There are two different questions. Expression steps ask for equality as functions on a stated domain. Equation steps ask whether real solution sets are preserved. Polynomial, rational and radical school algebra sits inside the decidable first-order theory of the reals. Variable exponents and logarithms sit near the boundary, so handle them by patterns and report `OUT_OF_FRAGMENT` otherwise. Accept using normal forms, reject using an exact counterexample, and use Schwartz-Zippel only as an independent cross-check.

### Cited Findings
- Richardson's theorem: for expressions built from rationals, π, ln 2, x, sin, exp and abs, deciding zero-equivalence is undecidable — [Constant problem](https://en.wikipedia.org/wiki/Constant_problem); [Symbolic Mathematical Computation 1965–1975](https://arxiv.org/pdf/2501.16457). Mirror sites of this article were low quality, so they were not used.
- The first-order theory of real closed fields is decidable (Tarski) — [Real closed field](https://www.wikipedia.com/wiki/Real_closed).
- Collins's CAD makes this effective, with doubly exponential complexity, and any CAD-based method has a doubly exponential lower bound — [graphsearch EPFL](https://graphsearch.epfl.ch/en/concept/43578228); [Bath tutorial](https://people.bath.ac.uk/masnnv/Talks/tut.pdf).
- Adding sine to the reals gives undecidability, since the integers become definable. Decidability of the reals with exponential is open, and would follow from Schanuel's conjecture — [Real closed field](https://www.wikipedia.com/wiki/Real_closed).
- Z3's NLSAT is a complete CAD-based method for nonlinear real arithmetic — [Improving NLSAT](https://arxiv.org/html/2406.02122v4).
- Schwartz-Zippel: a nonzero polynomial of total degree d vanishes at a random point from set S with probability at most d/|S|, independent of the number of variables — [PIT](https://en.wikipedia.org/wiki/Polynomial_identity_testing); [Harvard notes](https://people.seas.harvard.edu/%7Esalil/research/polys.pdf).
- Deterministic polynomial-time PIT in general is a major open problem and is tied to circuit lower bounds — [Kabanets and Impagliazzo](https://www.cs.montana.edu/courses/spring2004/513/resources/p355-kabanets.pdf).
- Tarski's high school problem: Wilkie gave an identity true over positive integers but not derivable from the 11 high-school axioms; countermodels go down to size 12. Sources give 1980 or 1981 for the date — [Wikipedia](https://en.wikipedia.org/wiki/Tarski%27s_high_school_algebra_problem); [High School Identities](https://didacticammath.uken.krakow.pl/article/view/3633).
- Sangwin's "An Audited Elementary Algebra" proposes explicitly tracking domains through a calculation to remove spurious and missing solutions — [Mathematical Gazette 2015](https://cambridge.org/core/services/aop-cambridge-core/content/view/1DBF9ABFC23E23BE62C1843A833D6A0B/S0025557215020458a.pdf/an_audited_elementary_algebra.pdf).
- STACK's student guide defines equivalent equations as having the same solutions with the same multiplicities, and warns that squaring is not an equivalence step — [STACK student docs](https://docs.stack-assessment.org/en/Students/Equivalence_reasoning/).
- Local experiment in SymPy 1.14:
  - `cancel((x²-1)/(x-1))` and `simplify` both give `x+1`, silently dropping x≠1.
  - `solveset(Eq((x²-1)/(x-1), 2), x, Reals)` correctly gives the empty set, so its solver respects the domain even though its simplifier does not.
  - `solveset(Eq(sqrt(x+2), x))` gives `{2}` and the squared form `x+2 = x²` gives `{-1, 2}`, exhibiting the extraneous root.
  - `sqrt(x**2)` stays unchanged for a generic symbol, becomes `Abs(r)` for real r, and `p` for positive p.

### Inferences
Decidability ladder for the scope:

| Fragment | Expression test | Equation test | Status |
|---|---|---|---|
| Linear, one variable | Coefficient compare | Solution set is ∅, {r} or ℝ | Exact and trivial |
| Polynomials | Expanded normal form | Univariate: real-root count of p, q and gcd (Sturm) | Decided |
| Rational functions | Cross-multiply or cancelled form, plus domain compare | Numerator roots minus denominator roots | Decided |
| Numeric radicals | Square-free basis | Exact in ℚ(√a, √b, …) | Decided if not nested; nested needs denesting or a Tarski call |
| `√(expr)`, `|expr|` | Encode as auxiliary real variables or case splits | Tarski sentence | Decided, cost grows with variables |
| Integer exponents | Polynomial or rational rules | Same | Decided |
| Rational exponents | Encode as radicals | Same | Decided, with base-sign care |
| `a^x`, log | Patterns only, for example equal bases | Patterns only | Open or conditional in general; report `OUT_OF_FRAGMENT` |
| Trig (if ever added) | Patterns only | Patterns only | Undecidable in general |

Verdict rules:
- Polynomial solution sets over ℝ are not settled by comparing normal forms. `x²+1=0` and `x²+2=0` have different polynomials but both have an empty real solution set. `x=1` and `(x-1)²=0` have the same set with different multiplicities. Decide sets by default. Make multiplicity a separate flag, because STACK's definition differs from plain set equality.
- `x(x-1)=x` to `x-1=1`, dividing by x, loses `x=0`. `√(x+2)=x` to `x+2=x²` gains `-1`. Report the actual root gained or lost, since that is the teaching moment.
- Domain must be first-class. `(x²-1)/(x-1)` and `x+1` are equal as formal rational functions, yet unequal as functions on ℝ. Report "equal except at x=1".
- Asymmetric evidence. Rejection has a certificate: one exact rational point where both sides are defined and differ is a proof. Acceptance rests on the normal form. Show the counterexample to the student.
- Deterministic black-box alternative for bounded degree (background): a polynomial with degree at most d in each of n variables that vanishes on a (d+1)ⁿ grid is zero. For school sizes this removes randomness from the identity check. It gives an independent evaluator-only oracle that shares no code with the expander.
- Schwartz-Zippel fits as an oracle cross-check using exact rationals and a pinned seed. Its role is to catch expander bugs, not to establish truth. Modular evaluation adds the risk of coefficients vanishing mod p, so prefer exact evaluation at school sizes.
- Tarski's high school result means a rule system over exponents can miss true identities even when the semantic check accepts them. So "valid but no named rule" must be a legal outcome.

### Gaps
- Performance of Z3 or QEPCAD on typical tutor sentences was not measured; Z3 is not installed here. How STACK handles domains and extraneous roots in practice was not confirmed: the main docs page did not cover it. Whether the tutor should count multiplicities is a pedagogical decision for the builder. Bounds on the cost of exact Sturm queries were not researched, though sizes are small.

## What is the algebra equivalent of perft?

### Takeaway
Define `rperft(problem, ruleset, depth)` returning three values: path count, distinct canonical states, and a digest of the sorted state serialisations. Pair it with an edge invariant: every edge must preserve the solution set, as judged by an independent oracle. The counts catch implementation divergence. Only the invariant catches a wrong rule. A local toy across three languages shows path counts alone miss a real bug.

### Cited Findings
- This builder's chess engine verifies move generation by perft against published counts at depths 1 to 4 in five standard positions, and checks incremental hash against recomputed hash at every node to depth 3 — `C:/Users/adame/Class_ai/docs/ARCHITECTURE.md` lines 823 to 824.
- Local experiment, the toy `rperft`. State is `ax+b=cx+d` with exact rationals, start `3x + 1/2 = 5x − 7/3`, seven moves (subtract cx, subtract ax, subtract b, subtract d, divide by a, divide by c, swap sides). It was implemented separately in Python `Fraction`, SBCL rationals and Rust `num-rational::BigRational`. Each state set was serialised as sorted `a|b|c|d` with every rational as `n/d`, then hashed with FNV-1a 64. All three outputs were identical after normalising Windows line endings (MD5 `5b121840…` on each), and there were 0 solution-set violations.

| Depth | Paths | Distinct states | Digest |
|---|---|---|---|
| 1 | 7 | 8 | 07acb98c6ec3fe13 |
| 2 | 41 | 28 | 6e041a7342b53dc3 |
| 3 | 209 | 56 | 809aab4f3dbb7cb3 |
| 4 | 967 | 70 | 19a45edb4a872f8f |
| 5 | 4,183 | 70 | 19a45edb4a872f8f |
| 6 | 17,245 | 70 | 19a45edb4a872f8f |
| 7 | 68,625 | 70 | 19a45edb4a872f8f |
| 8 | 265,903 | 70 | 19a45edb4a872f8f |

- Local experiment, mutation. I injected a bug into the Python version: "divide by a" no longer divides b. Path counts stayed identical at every depth (for example 265,903 at depth 8). Distinct states changed immediately (34 vs 28 at depth 2; 2,324 vs 70 at depth 8), and the solution-set invariant fired (1 violation at depth 1, 332 cumulative at depth 8).
- Local experiment: distinct states saturated at 70 by depth 4 while paths kept growing, so the toy's reachable graph is finite and fully enumerable.
- egg explanations can be used for automated testing or translation validation of e-graph results — [egg explanations tutorial](https://docs.rs/egg/latest/egg/tutorials/_03_explanations/index.html).
- Local experiment, oracle hazard: SymPy's Python-set order varies with `PYTHONHASHSEED`. Across 12 seeds, the set `{x,y,z}` printed in 5 orders and `list(free_symbols)` in 2. `solve`, `roots` and sorted output were stable in that sample. That is 12 seeds, so it is not a proof of stability.

### Inferences
Why the analogy is partial: perft has externally published numbers and FIDE-frozen rules. Algebra has neither, and counts change whenever a rule is added. So:
- Treat `rperft` values as versioned goldens keyed by a rule-set hash. They prove agreement and detect regressions, not truth.
- Truth comes from the edge invariant, which is the analogue of "each generated move is legal".
- Force a separately written reference implementation, as chess perft relies on independently derived counts. A naive evaluator-based Python version sharing no code is enough.

Oracle stack:

| Oracle | Checks | Independence | Hazard |
|---|---|---|---|
| Grid evaluation (own, minimal) | Identity | Evaluator only, no expander | Bounded degree only |
| SymPy | Identity, solution sets | Different language and authors | Auto-evaluation; `cancel` drops domain; pin `PYTHONHASHSEED`; sort results |
| Maxima | Identity, solve | Different codebase | If run on SBCL it shares bignum code with a Common Lisp engine; GPL, so keep it as an external process |
| Z3 | Equation equivalence as UNSAT of `φ xor ψ` | Decision procedure | Encode `√`, `/` and domains explicitly; `unknown` must not count as a pass |
| Lean | Rule soundness, per-solution proofs | Small kernel | Statement fidelity |

Test programme:
1. `rperft` goldens for a fixed problem set per topic, with both implementations in CI.
2. Edge invariant with all available oracles, exhaustively up to a depth and sampled beyond.
3. Property tests: `canon(parse(print(e)))=canon(e)`; `eval(e,p)=eval(canon(e),p)` at exact rational points; idempotent canonicalisation; idempotent normaliser.
4. Metamorphic tests: rename variables; permute commutative arguments; add the same term to both sides; scale by a nonzero constant; substitute `x→x+1` in an identity. Verdicts must not change, and canonical bytes must map predictably.
5. Order-independence: random normaliser rule order must give identical bytes.
6. Mutation testing as a scored metric: delete or corrupt each rule, and require the suite to catch it. The toy shows why this matters.
7. Rejection corpus: every buggy rule must be rejected by the verdict and matched by the labeller. Examples: `(a+b)²→a²+b²`, `√(a+b)→√a+√b`, `a/(b+c)→a/b+a/c`, sign errors on moving terms.
8. Hash cross-check, as in chess: incremental hash equals full recompute, if incremental hashing is ever added.

Design note: bound the graph by construction. The toy closes because coefficient moves are limited. Rules like "add k to both sides" have infinite branching unless k is drawn from terms present in the state. Recogniser rules with generic k need a parameter policy before `rperft` is even well defined. Keep goldens small enough to enumerate fully.

### Gaps
- I found no existing community benchmark of reachable-state counts for algebra, so nothing external to compare against. The numbers above are for a toy with seven rules, and the mutation result is one injected bug. Real rule sets have not been tried. Z3 and Maxima oracle use is proposed and not exercised.

## Could each solved step emit a certificate checked in Lean 4?

### Takeaway
Yes, for a golden corpus in CI, using `linear_combination` steps and a small lemma library. No, for live per-request checking. The better investment is one Lean theorem per rule schema, plus generated proofs for sample solutions. No prior tutor doing this was found, so this would be novel work, but the sceptical pattern it uses is old and well understood.

### Cited Findings
- Lean releases: v4.35.0, 12 October 2026, Apache-2.0 — [lean4 releases](https://github.com/leanprover/lean4/releases) (GitHub API). mathlib4 is Apache-2.0 and active — [mathlib4](https://github.com/leanprover-community/mathlib4).
- `linear_combination` is a certificate checker: it subtracts a weighted sum of hypotheses from the goal and closes the rest with `ring1`. It also supports inequalities, `(exp := n)` for equalities, and custom normalisers such as `field_simp` — [Mathlib docs](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/LinearCombination.html).
- `polyrith` is no longer supported: it relied on an external Sage server that has been shut down. `grobner` calls `grind`'s Gröbner module but gives no `linear_combination` suggestion — [Mathlib Polyrith](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/Polyrith.html). Status confirmed as of early 2026 documents.
- As of a December 2025 thread, `grobner` handles equalities not inequalities, and a Lean developer said `grind` has no non-linear real arithmetic support — [Zulip](https://leanprover-community.github.io/archive/stream/239415-metaprogramming-/-tactics/topic/Is.20there.20a.20substitute.20for.20polyrith.20yet.3F.html).
- `field_simp` clears denominators, and tries to prove denominators nonzero, skipping steps if that fails. It can use `≠ 0` hypotheses or order facts; `field` is shorthand for `field_simp` then `ring` — [Mathlib FieldSimp](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/FieldSimp.html).
- `grind`'s field mode rewrites `a/b` as `a * b⁻¹` and turns each disequality `p≠0` into `p * p⁻¹ = 1` — [Lean reference](https://lean-lang.org/doc/reference/latest/The--grind--tactic/Algebraic-Solver-_LPAR_Commutative-Rings___-Fields_RPAR_/).
- Mathlib defines `0⁻¹ = 0`, so `x/0 = 0`; Lean, Coq and Isabelle take this total-function approach, and the obligation moves to theorems needing a nonzero denominator — [Mathlib Field defs](https://florisvandoorn.com/LeanCourse24/docs/Mathlib/Algebra/Field/Defs.html); [Hillel Wayne](https://hillelwayne.com/post/divide-by-zero/).
- The theorem `√(ab)=√a·√b` carries hypotheses `a, b ≥ 0` in this style — [Zenn article](https://zenn.dev/leanja/articles/division_by_zero).
- `lean4checker` replays declarations through the kernel. `comparator` is the sandboxed gold standard against malicious proofs, and uses only the official kernel at the time of writing; more independent kernels are planned — [Lean reference, validating proofs](https://lean-lang.org/doc/reference/4.29.0/ValidatingProofs/).
- lean-egg builds Lean proofs from egg, so egg need not be trusted: a bad reconstruction is rejected by Lean. It is Apache-2.0, work in progress, and active as of October 2026 — [lean-egg](https://reservoir.lean-lang.org/@marcusrossel/egg).
- The Equational Theories Project reported proof reconstruction issues in lean-egg — [Blueprint](https://teorth.github.io/equational_theories/blueprint/egraphs-chapter.html).
- A 2024 paper on Lean e-graphs says its techniques are "partially unsound", which is tolerable because the kernel rejects bad proofs — [arXiv 2405.10188](https://ar5iv.labs.arxiv.org/html/2405.10188).
- Cost data, all community reports on varied hardware: full Mathlib cache about 5.1 GB (Jan 2025); `lake env lean Mathlib.lean` took about 1.7 s to 21 s (Dec 2024); partial fetch of modules is possible — [Zulip, cache](https://leanprover-community.github.io/archive/stream/270676-lean4/topic/deleting.20unused.20cache.html); [Zulip, import](https://leanprover-community.github.io/archive/stream/287929-mathlib4/topic/import.20Mathlib.20slows.20down.20loading.html).
- The closest verification parallel for solution-preservation is proving each algorithm's certificates: Li, Passmore and Paulson use untrusted programs to find certificates checked by verified internal procedures — [Isabelle univariate polynomial problems](https://core.ac.uk/download/96706533.pdf).

### Inferences
Illustrative certificates, **not compiled here, since Lean is not installed**:

```lean
-- equivalence with a constant scale: both directions
example (x : ℝ) : 2*x = 4 ↔ x = 2 := by
  constructor <;> intro h
  · linear_combination (1/2) * h
  · linear_combination 2 * h

-- a non-constant step must carry its hypothesis
example (x : ℝ) (hx : x ≠ 1) : (x^2 - 1) / (x - 1) = x + 1 := by
  have : x - 1 ≠ 0 := sub_ne_zero.mpr hx
  field_simp
  ring
```

- The total-division convention creates a specific trap. Lean's `x/0=0` is not school mathematics. Every certificate must state domain hypotheses explicitly. The generated theorem has to be `(domain) → (A ↔ B)`, not simply `A ↔ B`, or a true Lean statement could certify a false school claim, or vice versa. `√` has the same issue. I believe `Real.sqrt` returns 0 on negatives, though that was not confirmed in a source this session.
- Certificates by step type:
  - Equivalence by constant: `linear_combination` both ways.
  - Polynomial identity: `ring`.
  - Fractions: `field_simp; ring` with `≠ 0` hypotheses.
  - Solution-set steps with gained or lost roots: a theorem of the form `A → B` plus a stated exception set.
  - Squaring: `a = b → a² = b²`, one direction only, and the certificate honestly proves implication.
- Prove rule schemas once. A library of perhaps 30 to 60 lemmas over `ℝ` (for example `add_both_sides`, `div_both_sides_of_ne_zero`, `sq_implies`) is a one-time, reviewable cost. The engine then emits instantiations. This scales better than a tactic call per step, and the Lean file reads as a proof trace.
- Practical shape: batch `lake build` in CI on a pinned toolchain, with a narrow Mathlib import, run over a golden corpus of a few hundred solutions. This is feasible for a small project once the engine exists (my estimate; not tested). Live use is not sensible given multi-GB dependencies and per-process start-up, and is unnecessary because rule-schema soundness plus Tier A covers the live path.
- Do not make Lean mandatory for the tutor's run time. Treat it as a build-time verifier.
- Certify the engine's claims and not the search. Lean never needs to trust the matcher or solver.
- Skip lean-egg for now: it is work in progress, and `linear_combination` steps are simpler.
- Statement fidelity is the weakest link. Keep the Lean printer tiny, have a human review a sample of statements, and test by round trip.

### Gaps
- Nothing was compiled, so proof time per step, Lean-without-Mathlib feasibility (core `Rat` with `grind`) and actual import cost are unmeasured. A 2026 update on `polyrith` or a replacement was not found. I did not find lean4lean or other independent kernel status. No prior work on Lean-certified school algebra tutors was found.

## What libraries exist for bignum, rationals and rewriting in Common Lisp and Rust?

### Takeaway
Common Lisp needs no library for rationals. In Rust, default to `num-rational` plus `num-bigint` (MIT or Apache-2.0), with `dashu` worth evaluating. Avoid LGPL `rug` and `malachite` unless the performance is needed, and do not depend on Symbolica in a public project. Write the small AC matcher yourself in both languages, because that is what gives two independent implementations.

### Cited Findings

Data read from crates.io, PyPI and the GitHub API on 31 October 2026.

| Library | Language | Latest | Date | Licence | Notes |
|---|---|---|---|---|---|
| Built-in rationals and integers | CL | ANSI | n/a | n/a | [CLHS 12.1.3.2](https://www.lispworks.com/documentation/HyperSpec/Body/12_acb.htm) mandates reduced form |
| sb-gmp | CL (SBCL contrib) | ships with SBCL | n/a | Links libgmp at run time | Optional; replaces bignum and rational ops via `(SB-GMP:INSTALL-GMP-FUNS)` — [README](https://repo.or.cz/sbcl.git/blob/HEAD:/contrib/sb-gmp/README.md) |
| Trivia | CL | no recent push | last push 2024-09-04 | LLGPL per [manual](https://quickref.common-lisp.net/trivia.html) | Pattern matching only, not rewriting; [MacPorts](https://ports.macports.org/api/v1/ports/cl-trivia/?format=api) |
| num-bigint | Rust | 0.5.1 | 2026-07-05 | MIT OR Apache-2.0 | [crates.io](https://crates.io/api/v1/crates/num-bigint) |
| num-rational | Rust | 0.4.2 | 2024-05-08 | MIT OR Apache-2.0 | 444M downloads; [crates.io](https://crates.io/api/v1/crates/num-rational); locally resolved `num-bigint` 0.4.8, not 0.5 |
| dashu | Rust | 0.6.2 | 2026-10-02 | MIT OR Apache-2.0 | [crates.io](https://crates.io/api/v1/crates/dashu) |
| malachite | Rust | 0.14.0 | 2026-10-13 | LGPL-3.0-only | Active; [crates.io](https://crates.io/api/v1/crates/malachite) |
| rug | Rust | 1.30.0 | 2026-04-27 | LGPL-3.0+ | Repository on [GitLab](https://gitlab.com/tspiteri/rug); [crates.io](https://crates.io/api/v1/crates/rug) |
| egg | Rust | 0.11.0 | 2025-12-04 | MIT | Repo pushed 2026-09-28; [crates.io](https://crates.io/api/v1/crates/egg) |
| egglog | Rust | 3.0.0 | 2026-08-19 | MIT | [crates.io](https://crates.io/api/v1/crates/egglog) |
| Symbolica | Rust | 3.0.2 | 2026-10-30 | Source-available, non-standard | [crates.io](https://crates.io/api/v1/crates/symbolica); [licence](https://symbolica.io/license/) |
| SymPy | Python | 1.14.0 | 2025-04-27 | BSD | [PyPI](https://pypi.org/pypi/sympy/json) |
| Maxima | CL | 5.50.0 | Packaged Aug–Sep 2026 | GPL; [Arch](https://archlinux.org/packages/extra-testing/x86_64/maxima/) says GPL-2.0-only, [Cygwin](https://cygwin.com/cygwin/packages/summary/maxima-src.html) says GPLv2+ | Distro data, not upstream |
| Lean, mathlib4, lean-egg | Lean | v4.35.0 | 2026-10-12 | Apache-2.0 | GitHub API |

- Conflict: a search summary found no evidence of egglog 3.0, while crates.io lists 3.0.0 dated 2026-08-19. crates.io is the primary source, so I use that.
- egglog proof support: 2.0.0 (February 2026) added "proof preparation and term encoding" and still calls the project "fairly experimental". Its proof format is based on a Rocq format and checker. PR #850 was speeding proof generation in April 2026 — [changelog](https://docs.rs/crate/egglog/2.0.0/source/CHANGELOG.md); [proof format](https://docs.rs/egglog-bridge/2.0.0/egglog_bridge/proof_format/index.html); [PR 850](https://github.gg22.workers.dev/egraphs-good/egglog/pull/850).
- Symbolica terms: free for hobbyists not employed or affiliated; a free one-core tier for academic and non-commercial use; Standard is €3,000 per year per developer machine, with server or CI use quoted separately. Its source licence "restricts copying and distribution". OEM or library keys need a signed agreement — [Symbolica licence](https://symbolica.io/license/). The about page says the code may be read but not copied into another product without permission — [Why Symbolica](https://symbolica.io/about.html).
- One forum report says Maxima is much slower on CCL than SBCL because SBCL uses GMP for heavy bignum work, which conflicts with sb-gmp being an optional contrib, so treat it as unverified — [CCL discussion](https://github.com/Clozure/ccl/discussions/443).
- The only term-rewriting CAS the search surfaced was Loris, in C++ with early-stage matching. Fateman's Maxima-oriented matcher is an older standalone program — [Loris](https://www.github.com/rljacobson/loris); [Fateman](https://people.eecs.berkeley.edu/~fateman/lisp/e18w.lisp).
- Herbie's repository is active; the GitHub API gives no SPDX licence identifier, so it needs reading directly — [herbie](https://github.com/herbie-fp/herbie).
- Z3's repository is active and the API also gave no SPDX identifier. It is MIT as I recall (background) — [z3](https://github.com/Z3Prover/z3).

### Inferences
- `egg` is not needed in the core, but if used it brings no licence problem.
- LGPL in a statically linked Rust binary is awkward because it implies providing a way to relink. For a public project with no performance need, avoid the question. Get advice if `malachite` becomes attractive.
- GPL Maxima as a CI-only external process, not linked or vendored, should not affect the project's licence (my understanding, not legal advice). Do not copy its source into a permissively licensed repo.
- `num-rational` has had no 0.4 release since 2024 while `num-bigint` moved to 0.5. Direct use works, but it is a maintenance flag. Keep arithmetic behind a thin module so it can be swapped for `dashu` or similar.
- Small school numbers mean bignum speed will rarely matter. `sb-gmp` and `rug` add native dependencies for no likely benefit.
- Symbolica is unsuitable: its licence blocks a clean public release, and its normal-form design targets a different problem (large-scale physics expressions).

### Gaps
- Maxima's exact upstream version and licence text were not confirmed from upstream. Trivia's licence field on GitHub is unspecified, so the LLGPL claim rests on its reference manual. Whether dashu rationals give the same canonical invariants as `num-rational` was not tested. No maintained Common Lisp AC-rewriting library was found, though the search was shallow. No Common Lisp e-graph library surfaced.

## How do Common Lisp and Rust numeric semantics differ in ways that could break a bit-identical rewrite?

### Takeaway
Exact rational arithmetic itself matches; the toy digest was byte-identical across three languages. The danger lies at the edges: rounding functions, leakage to floats in Common Lisp, unnormalised values in Rust, fixed-width overflow, and any hash-order dependence. Pin all of these down with a written numeric specification, and compare serialised bytes rather than language values.

### Cited Findings
- CL requires reduced rationals with positive denominator, and an integer when the denominator divides the numerator — [CLHS 12.1.3.2](https://www.lispworks.com/documentation/HyperSpec/Body/12_acb.htm).
- `expt` is exact for rational base and integer power; otherwise "a floating-point approximation might result" — [CLHS expt](https://www.lispworks.com/documentation/HyperSpec/Body/f_exp_e.htm).
- Rust integer division rounds toward zero, and remainder takes the dividend's sign. Overflow panics in debug mode, `MIN / -1` panics regardless of flags, and integer division by zero panics — [Rust reference](https://doc.rust-lang.org/reference/expressions/operator-expr.html).
- `Ratio::new` panics on zero denominator; `new_raw` neither checks nor reduces; only `new_raw` can produce an unreduced fraction; `checked_*` return `None` on overflow or division by zero — [num-rational docs](https://docs.rs/num-rational/latest/num_rational/struct.Ratio.html).
- `HashMap` is randomly seeded and iterates in arbitrary order — [Rust HashMap](https://doc.rust-lang.org/std/collections/struct.HashMap.html).
- CLHS `maphash` says nothing about iteration order, and leaves additions during traversal unspecified — [CLHS maphash](https://www.lispworks.com/documentation/HyperSpec/Body/f_maphas.htm).

Local experiment results, run on SBCL 2.6.9, rustc 1.97.1, `num-rational` 0.4.2, Python 3.11:

| Operation | SBCL | Rust | Hazard |
|---|---|---|---|
| `-7 ÷ 2` on integers | `/` gives `-7/2` exactly; `floor` -4; `truncate` -3 | `/` gives -3 | Same symbol, different maths |
| Remainder -7, 2 | `rem` -1, `mod` 1 | `%` -1, `rem_euclid` 1 | Agree here |
| Remainder -7, -2 | `mod` -1 | `rem_euclid` 1, `%` -1 | `mod` ≠ `rem_euclid` for negative divisors |
| Round 5/2 | `round` 2 (half to even); `(round 7 2)` 4 | `Ratio::round` 3 (half away from zero) | **Silent mismatch**; -5/2 gives -2 vs -3 |
| Floor -5/2 | -3 | -3 | Agrees |
| `4/2` | Integer `2` (type changes) | `Ratio`, denom 1, prints `2` | Print `n/d` uniformly |
| `6/-4` | `-3/2`, numerator -3, denominator 2 | numer -3, denom 2 | Agrees via `new` |
| `new_raw(2,-4)` | n/a | Prints `2/-4`, `== -1/2` is true, hashes equal, denom -4 | **Eq and Hash hide a non-canonical value that changes serialised bytes** |
| Fractional powers | `(expt 4 1/2)` 2.0, `(expt 8 1/3)` 2.0, `(sqrt 4)` 2.0 | n/a, no such op on `Ratio` | **Silent float leak**; use `isqrt` and an exact perfect-square test |
| Mixed arithmetic | `(+ 1/3 0.5)` 0.8333334 | Type error | Contagion turns exact to float |
| Reading `0.1` | Single float; `rational` gives 13421773/134217728; `rationalize` gives 1/10 | n/a | Never use the reader on decimals; parse digits into a rational |
| Equality | `(eql 1 1.0)` NIL, `(= 1 1.0)` T, `(equal 1/2 2/4)` T | Type-separated | Use one equality predicate throughout |
| Overflow | Bignum, silent | `2⁴⁰·2⁴⁰` `wrapping_mul` gives 0; `checked_mul` `None`; `Rational64` multiply panicked | Use bignums, never fixed width |
| `1/0` | Signals `DIVISION-BY-ZERO` | Panics; `checked_div` `None` | SymPy gives `zoo`, and Lean gives 0 |
| Hash iteration | `maphash` gave (5 2 9 1 7), showing slot reuse | 3 runs gave 3 orders | Never iterate unsorted |
| Native hash | `sxhash` implementation-defined | `DefaultHasher` not a portable spec | Write own hash over canonical bytes |

- Python comparison, same session: `round(Fraction(5,2))` gives 2 (half-even, matching CL), `-7//2` gives -4, `-7%-2` gives -1.

### Inferences
Numeric specification to write before coding:
- Rational means an arbitrary-precision `n/d`, `gcd(n,d)=1`, `d>0`, zero as `0/1`. Serialise always as `n/d`, in base 10, ASCII.
- No floats anywhere in core. On SBCL add a test or lint for `float`, `sqrt`, `expt` with non-integer exponent, and for float literals. In CL, consider a wrapper package exposing only allowed operations.
- Define `floor_div`, `mod_floor` and any rounding explicitly, with test vectors, and never rely on language defaults. Avoid rounding in core entirely if possible.
- In Rust ban `new_raw`, `f64` and `HashMap` iteration in core with a lint such as Clippy's `disallowed_methods`, and use `BTreeMap`. A test should check canonical invariants at the serialisation boundary, because `==` will not catch them.
- Total order on terms: specified as a comparison on canonical bytes or a stated structural order. CL `sort` is not guaranteed stable (background), so ties must be impossible.
- Sort with byte-order comparison. `string<` on ASCII agrees with Rust byte comparison. Restrict canonical text to ASCII, with variables as ASCII identifiers.
- CL hashes need explicit `logand` to 64 bits, which the toy used.
- Do not depend on `*print-base*`, `*print-radix*` or `*read-default-float-format*` state. Bind them or avoid `format ~a` on numbers.
- Line endings differ: my first compare failed only because Python on Windows wrote CRLF. Hash bytes in memory, or force LF in test output.
- Compare at every level: canonical bytes per state, digest per depth, and first-divergence reporting, so a mismatch names the exact state and rule.
- If two implementations are not actually required for production, the Rust one still earns its keep as an independent checker. Write it from the spec, not by translating the Lisp, or the two will share misreadings.

### Gaps
- `dashu` and `malachite` rounding and raw-constructor behaviour were not tested. The SymPy hash-seed sample was only 12 seeds. CL `sort` stability is background. Cross-implementation CL behaviour on CCL or ECL was not tested; SBCL only. SBCL's `maphash` pattern is one observation, not a documented guarantee.
