# Prior Symbolic and Rule-Based Maths Tutors and Solvers: Architecture Survey (as of October 2026)

Evidence labels used below:
- **[read]**: I read the source text directly.
- **[abstract]**: I saw only an abstract, a repository page or a search excerpt.
- **[secondary]**: a summary by someone other than the system's authors.

## How do these systems work internally?

### Takeaway
Six families of design recur. (1) Production-rule model tracing runs a generative model of the student. (2) Example tracing matches against authored solution graphs. (3) Constraint checking tests the state only. (4) Precomputed solution graphs are combined with an algebra oracle (Andes). (5) User-driven operator application with side-condition proving (MathXpert). (6) Rewrite rules under an explicit control layer (PRESS meta-level inference, Ideas strategies). Consumer step solvers appear to be forward solvers that narrate their own path, and they do not diagnose student work. General CASs (Maxima, SymPy `solve`) cannot be retrofitted to produce textbook steps.

### Cited Findings

**Cognitive Tutor / model tracing**
- The tutors were built around production-system cognitive models in ACT for LISP, geometry and algebra, under eight design principles loosely based on ACT theory. Students learn production rules by applying declarative knowledge during problem solving. [abstract] — [Anderson et al. 1995, CMU repository](https://kilthub.cmu.edu/articles/journal_contribution/Cognitive_Tutors_Lessons_Learned/6469901); [ARI report version](https://apps.dtic.mil/sti/pdfs/ADA312246.pdf)
- A model-tracing tutor treats a student action as matched when a rule generates it. A non-match, or a match to a buggy rule, means an error, and matched rules feed knowledge tracing as skill evidence. [secondary] — [Alkhatlan & Kalita survey](https://arxiv.org/pdf/1812.09628)
- Feedback has three forms: flag feedback (green or red), a buggy message attached to a specific wrong answer, and a hint chain that ends by telling the student what to type. [secondary] — [Alkhatlan & Kalita](https://arxiv.org/pdf/1812.09628)
- CTAT provides three engines: the example tracer plus two model tracers, for Jess and TDK cognitive models. [read] — [Aleven et al. 2009](https://learnlab.org/wp-content/uploads/2025/07/AlevenMcLarenSewallKoedinger2009.pdf). Later CTAT rule tutors are written in Nools, with tutor flow using backtracking, halt and `checkSAI`. [abstract] — [LearnLab course](https://learnlab.org/certificate/courses/rule-based-cognitive-modeling-for-intelligent-tutors/)
- Scale: about 600,000 students a year in 2,600 schools in 2007. [abstract] — [Ritter et al. 2007](https://kilthub.cmu.edu/articles/journal_contribution/Cognitive_Tutor_Applied_research_in_mathematics_education/6613979). A RAND study of about 17,000 students in 150 schools found a year of Cognitive Tutor Algebra almost doubled learning relative to business as usual. [read, as reported by Aleven] — [Aleven et al. 2016](https://learnlab.org/wp-content/uploads/2025/07/ctat-ijaied-commentary-2014-v09-APA-6.pdf)

**CTAT example-tracing tutors**
- Model tracers interpret behaviour with a generalised rule-based cognitive model, while example tracers use generalised examples of problem solving. [read] — [Aleven et al. 2016](https://learnlab.org/wp-content/uploads/2025/07/ctat-ijaied-commentary-2014-v09-APA-6.pdf)
- The behavior graph is generalised with ordered and unordered link groups, input ranges, Excel-like formulas on links, and Mass Production templates. These mechanisms merge multiple paths into one, which also helps maintenance. [read] — [Aleven et al. 2009](https://learnlab.org/wp-content/uploads/2025/07/AlevenMcLarenSewallKoedinger2009.pdf)
- Most CTAT tutors have been example tracers, because those are easier to author and debug than rule-based Cognitive Tutors. Usage then stood at about 48,000,000 transactions from 44,000 students over 62,000 hours, and the tracer was ported to client-side JavaScript. [read] — [Aleven et al. 2016](https://learnlab.org/wp-content/uploads/2025/07/ctat-ijaied-commentary-2014-v09-APA-6.pdf)

**Lynnette**
- A step-based linear-equation tutor with immediate feedback, hints, a suggested next step and a KC skill model. One paper describes it as open source. KC examples are "distribute-division" and "divide-const". Example of a suggested step: "2x / 2 + 4 / 2 = 6 / 2". [read] — [Borchers et al. 2025](https://arxiv.org/pdf/2504.05570)
- The closest architectural evidence is the Waalkens equation tutor, an example-tracing tutor in CTAT with a fixed standard order (Distribute, Combine, Move, Divide) in its strict version. The thesis does not use the name Lynnette. [read] — [Waalkens 2011 thesis](https://fse.studenttheses.ub.rug.nl/9549/1/AI-MHMC-2011-M.S.WAALKENS.pdf)
- One source suggests model tracing may suit equation solving better. [abstract] — [LearnLab](https://learnlab.org/?p=5960)

**Andes**
- Students enter a whole derivation and receive feedback on each step, rather than entering only the answer. It replaces only homework pencil and paper. It was evaluated at the US Naval Academy each fall from 1999 to 2003. [abstract] — [VanLehn et al. 2005, Lessons Learned](https://content.iospress.com/articles/international-journal-of-artificial-intelligence-in-education/jai15-3-02); [Five Years of Evaluations](https://researchr.org/publication/VanLehnLSSSTTWW05%3A0/bibtex)
- An Action Interpreter looks each entry up in a network called the solution graph, which models the solution space, and gives immediate correctness feedback. [abstract] — [Conati, Gertner & VanLehn](https://www.cse.unr.edu/~sjose/Papers%20Referenced/Using%20Bayesian%20Networks%20to%20Manage%20Uncertainty%20in%20Student%20Modeling.pdf)
- A dedicated algebra subsystem solves equation systems, checks the validity of student equations, tests independence from a set of equations, and carries dimensional units throughout. [abstract] — [Shapiro 2005](https://telearn.archives-ouvertes.fr/hal-00197304)
- One paper describes an algorithm that searches for a set of primitive equations whose combined gradients match the gradient of the student's equation at the solution point. [abstract, not opened] — [Springer article](https://link.springer.com/article/10.1007/s40593-015-0067-7/fulltext.html)
- Andes gives a "what's wrong with this?" control for error-specific feedback, marks a wrong step red and lets the student ask. For slips such as a missing unit it remediates immediately. [read] — [VanLehn 2006](https://www.cs.uky.edu/~sgware/reading/papers/vanlehn2006behavior.pdf)
- The repository layout shows `SGG` (Solution Graph Generator), `KB`, `Knowledge`, `Algebra`, `Help`, `help-server` and `web-UI`, with `.asd` and `.cl` files. [abstract, layout inferred from names] — [bvds/andes](https://github.com/bvds/andes)

**Constraint-based modelling (Ohlsson; SQL-Tutor; ASPIRE)**
- A constraint is an ordered pair (Cr, Cs): if the relevance condition holds, the satisfaction condition must hold too. CBM captures domain principles rather than a correct-and-buggy solution space, so it can advise on a mistake it cannot represent. [secondary] — [Alkhatlan & Kalita](https://arxiv.org/pdf/1812.09628); [Mitrovic slides](https://core.ac.uk/download/35458518.pdf) (read)
- Example semantic constraint: the solution must contain every entity in the ideal solution. KERMIT has 88 constraints, split into syntactic and semantic. [read] — [Mitrovic slides](https://core.ac.uk/download/35458518.pdf). So semantic constraints compare against a stored ideal solution, a dependency worth noting.
- SQL-Tutor constraints are described as LISP code fragments, with domain structural knowledge embedded via ad hoc functions. [abstract] — [Hamburg PhD thesis](https://nats-www.informatik.uni-hamburg.de:443/pub/INCOM/Literatur/phd_0301.pdf)
- ASPIRE has an authoring server and a tutoring server. The author describes the domain as an ontology, syntax constraints are induced automatically, and semantic constraints are induced with author help. [abstract] — [Mitrovic et al. 2009 entry](https://researchers.mq.edu.au/en/publications/aspire-an-authoring-system-and-deployment-environment-for-constra/); [Mitrovic slides](https://core.ac.uk/download/35458518.pdf)
- Per-constraint learning curves are smooth, offered as support for the representation's psychological plausibility. [abstract] — [Ohlsson & Mitrovic 2006](https://geodesic.mathdoc.fr/item/CSIS_2006_3_1_a1)

**MathXpert / Mathpert (Beeson)**
- It began in 1985, and a full rewrite in C began in 1990. [abstract] — [Beeson's page](https://www.cs.sjsu.edu/~beeson/Papers/mppubs.html)
- The student picks each step and the software handles the low-level detail. Named principles include cognitive fidelity, glass box and correctness. [abstract] — [Beeson 1998 entry](https://bibbase.org/network/publication/beeson-designprinciplesofmathpertsoftwaretosupporteducationinalgebraandcalculus-1998)
- About 1,600 operations. Each may carry side conditions. It is a rewrite-style engine that does not search for proofs. [read] — [Beeson, AAR Newsletter 51](https://aarinc.org/Newsletters/051-2001-04.html)
- Each line is the right-hand side of a sequent whose unwritten left side lists assumptions in force. Side conditions use "infer, refute, assume": try to infer, then to refute, and otherwise assume and proceed. Example: dividing x(x-1)=0 by x generates an assumption, and the line that looks wrong stays formally correct under it. [read] — [Beeson QED20 slides](https://www.cs.ru.nl/qed20/slides/beeson-qed20.pdf)
- Undefined terms are handled with the Logic of Partial Terms. [abstract] — [Beeson 1998 entry](https://bibbase.org/network/publication/beeson-designprinciplesofmathpertsoftwaretosupporteducationinalgebraandcalculus-1998)

**PRESS**
- PRolog Equation Solving System for symbolic, transcendental, non-differential equations. It was built as the equation module for MECHO, and its test equations came largely from A-level exams. Algebra is an object-level theory, and heuristic control is a separate meta-level theory. [abstract] — [Sterling et al. 1982](https://link.springer.com/chapter/10.1007/3-540-11607-9_13)
- Named methods include Isolation, Collection and Attraction. Rewrite systems often use rules in one direction to avoid looping and so become incomplete. PRESS uses rules in both directions and infers the direction. LP extends this to learn techniques by Precondition Analysis, even from one example. [abstract] — [Silver 1984 thesis](https://era.ed.ac.uk/handle/1842/26932)
- Meta-level inference is claimed to cut search sharply, give modular programs, aid proofs of program properties, and enable learning. [abstract] — [Bundy & Welham 1981](https://dblp.dagstuhl.de/rec/journals/ai/BundyW81.html)

**BUGGY / DEBUGGY**
- BUGGY represents a skill as a procedural network, substitutes buggy variants of subskills, and uses a catalogue to generate diagnostic tests. [secondary] — [Krige page](https://tecfaetu.unige.ch/staf/staf-d/krige/staf11/buggy.html); [Brown & Burton 1978 record](https://www.bohrium.com/paper-details/diagnostic-models-for-procedural-bugs-in-basic-mathematical-skills/812131785361063937-7932)
- DEBUGGY adds coercion, which holds knowledge of frequent irregularities in order to handle noisy data. [secondary] — [Krige page](https://tecfaetu.unige.ch/staf/staf-d/krige/staf11/buggy.html)
- The two were used on thousands of students' work to build a catalogue of place-value subtraction bugs. Repair theory then tried to derive bugs from incomplete procedures, rather than enumerate them. [abstract] — [Brown & VanLehn 1980](https://www.lri.fr/~mbl/Stanford/CS477/papers/RepairTheory-SeelyBrown.pdf)

**Sleeman LMS / PIXIE**
- LMS holds domain rules and mal-rules such as MNTORHS (moves a number across without changing its sign), and it diagnoses against a database of them. [read] — [Sleeman 1984](https://escholarship.org/uc/item/3k96n278)
- PIXIE is the student-modelling performance system. INFER* and MALGEN extend its domain theory. [abstract] — [Sleeman, Hirsh, Ellery & Kim 1990](https://link.springer.com/content/pdf/10.1007/BF00115893.pdf)

**Ideas framework (added as the closest living analogue)**
- A strategy defines valid sequences of rewrite rules, so tracking a student's intermediate steps becomes a parsing problem. The formalism resembles context-free grammars with strategy-specific constructs. [abstract] — [Heeren, Jeuring & Gerdes](https://cs.ou.nl/members/bastiaan/StrategiesForExercisesJournal.pdf)
- Misconceptions are written as buggy rules with specialised feedback text, and buggy strategies describe procedural mistakes. [read] — [Jeuring slides](https://webspace.science.uu.nl/~sosno002/teaching/2017_2018/t4l/Slides/ProceduralSkills.pdf)
- Administrative rules such as term navigation are applied silently. Interleaving was added because students perform tasks concurrently. [abstract] — [Heeren & Jeuring 2011](https://ics-archive.science.uu.nl/research/techreps/repo/CS-2011/2011-016.pdf)

**Khan Academy**
- `khan-exercises`: each exercise was an HTML file, and a jQuery plugin made it interactive. It is deprecated, and new exercises are stored as individual Perseus questions in a datastore. [read] — [Khan/khan-exercises](https://github.com/Khan/khan-exercises)
- KAS is a lightweight JS CAS for comparing expressions and equations, called as `KAS.compare(...).equal`. [abstract, third-party copy] — [socket.dev KAS](https://socket.dev/npm/package/@perseus-with-complex-numbers/kas/overview/1.0.3)

**Photomath-style solvers**
- Photomath is described as a CAS with augmented OCR, with step display on top. [secondary] — [Wikipedia mirror](https://cavac.at/cavacopedia/Photomath). Google announced the deal in May 2022 and closed in 2023. [secondary] — [Croatia Week](https://www.croatiaweek.com/google-to-acquire-croatian-maths-app-photomath/). I found no primary engineering source.
- `mathsteps` shows the open pattern: `simplifyExpression` and `solveEquation` return steps with old node, new node, `changeType` and nested `substeps`, for example `ADD_POLYNOMIAL_TERMS` and `SIMPLIFY_LEFT_SIDE`. [read] — [google/mathsteps](https://github.com/google/mathsteps)

**SymPy and Maxima**
- `integral_steps` returns a rule tree that `manualintegrate` evaluates, and the output needs SymPy Gamma's `intsteps.py` to be readable. [abstract] — [SymPy list thread](https://groups.google.com/g/sympy/c/p4GDkE_gpgc); [Stack Overflow archive](https://kiwix.lema.org/stackoverflow.com_en_all_2023-11/questions/48997931/sympy-step-by-step-solution-of-integrals)
- "Show steps" for solvers has been open since 2012, with no assignee, and no substantive activity since 2018. [read] — [sympy issue 6293](https://github.com/sympy/sympy/issues/6293)
- Maxima has no step mode as of January 2026. Developers say internal methods generally do not follow taught steps, so tracing will not make a useful tutorial, and they suggest writing separate procedures per problem type. [read] — [maxima-discuss, 14 Jan 2026](https://sourceforge.net/p/maxima/mailman/message/59283466/)

**Status as of October 2026**

| System | Status | Evidence |
|---|---|---|
| Cognitive Tutor | Alive as MATHia, commercial | [Carnegie Learning press, June 2026](https://www.carnegielearning.com/company/press/mathia-adventure-wins-gamified-digital-learning-solution-of-year-edtech-breakthrough-awards); over 500,000 students a year per [IES grant](https://ies.ed.gov/use-work/awards/mathia-digital-learning-platform-supporting-core-and-supplemental-instruction-middle-and-high-school) |
| CTAT, Lynnette | In research use | [Borchers 2025](https://arxiv.org/pdf/2504.05570); [CTAT repo](https://github.com/CMUCTAT/CTAT) |
| Ideas | Alive: 1.9.1 uploaded 5 Sept 2026 | [Hackage](https://hackage.haskell.org/package/ideas) |
| Apprentice Learner | Active to at least Oct 2025 | [apprenticelearner](https://github.com/apprenticelearner) |
| OATutor | Active, piloted Fall 2024 | [CAHLR/OATutor](https://github.com/CAHLR/OATutor) |
| Perseus | Active, closed to outside contributions | [Khan/perseus](https://github.com/Khan/perseus) |
| khan-exercises | Dead: archived 11 May 2021 | [repo](https://github.com/Khan/khan-exercises) |
| mathsteps | Dead: archived 29 Aug 2024 | [repo](https://github.com/google/mathsteps) |
| Photomath | Owned by Google; current status unverified | [9to5Google 2024](https://9to5google.com/2024/02/29/photomath-google-app/) |
| Andes | Code public; deployment status unverified | [bvds/andes](https://github.com/bvds/andes) |
| MathXpert, SQL-Tutor, ASPIRE | Unverified | See Gaps |
| PRESS, BUGGY, DEBUGGY, LMS, PIXIE | Historical; no running code found | See question on open source |

### Inferences
- The families differ in the question asked at each step. Model tracing asks "which rule made this?". Constraints ask "is this state lawful?". Example tracing asks "is this a known edge?". Andes asks "is this entailed by the problem's solution set, and which principle?". Ideas asks "does this parse as a strategy prefix?". A tutor can layer these: validity oracle first, attribution second.
- The Andes pattern of oracle plus solution graph looks like the strongest reusable design for an algebra tutor, because correctness does not depend on rule coverage.
- MathXpert's assumption tracking addresses something most tutors omit: domain conditions. An equivalence check that ignores them will accept or reject steps wrongly around division by a variable.
- Forward step solvers and diagnosers are different products. A step solver supplies hints and a worked path, but does not interpret student steps on its own.

### Gaps
- **Access limits.** Blocked or unreadable in this session: Anderson et al. 1995 full text, Andes Lessons Learned full text, Mitrovic 2010 chapter, Mitrovic/Koedinger/Martin 2003, Kodaganallur 2005. The PRESS PDF and the Repair Theory PDF are scanned, and OCR was not available. Findings on these are from abstracts or secondary sources, so a later pass should open them.
- Cognitive Tutor internals not confirmed from primary text: production match algorithm, conflict resolution, and TDK's host language.
- Lynnette's current implementation (rules or example tracing) was not confirmed, nor was its link to the Waalkens tutor.
- Definitions of Isolation, Collection and Attraction are not given here, because I saw only headings. As I recall them, isolation strips outer functions, collection reduces occurrences of the unknown, and attraction moves occurrences closer. Verify this in Silver's thesis or the Edinburgh PDF.
- Photomath, Microsoft Math Solver and Wolfram step engines: no primary technical source found.
- MathXpert's current status and licence: Beeson's site refused connections during this session. ASPIRE's and SQL-Tutor's live status were not confirmed.

## How do they decide a step is valid, and recognise a wrong step as a specific bug?

### Takeaway
Validity and diagnosis are separate jobs and are best kept separate. Validity can come from generation (rule or graph match), from a semantic oracle, or from constraints. Specific-bug recognition almost always needs enumerated error knowledge (mal-rules or bug libraries, written by hand or by a perturbation schema). Constraints name which principle was violated, not what the student was thinking.

### Cited Findings
- VanLehn divides inner-loop services into minimal feedback, next-step hints and error-specific feedback, each needing different expertise. A system that only separates correct from incorrect can give minimal feedback but no hints. Error-specific feedback needs knowledge of error types. [read] — [VanLehn 2006](https://www.cs.uky.edu/~sgware/reading/papers/vanlehn2006behavior.pdf)
- There are three policies for unrecognised steps: treat as incorrect (Algebra Cognitive Tutor), treat as correct (SQL-Tutor), or report "unrecognizable". [read] — [VanLehn 2006](https://www.cs.uky.edu/~sgware/reading/papers/vanlehn2006behavior.pdf)
- Sleeman defines a manipulative mal-rule as a variant of a correct rule with one substage omitted or replaced. That is a perturbation schema. For example, omitting the division gives 4*X = 6 becoming X = 6, and X = 6/4 becoming X = 3/4 or X = 6/2 is an omitted substep of SIMPLIFY. [read] — [Sleeman 1984](https://escholarship.org/uc/item/3k96n278)
- The schema over-generates: it yields many mal-rules that were never observed. Sleeman suggests students' sense of acceptable answer form explains the gaps, since nobody writes X = 6/ or X = /4. [read] — [Sleeman 1984](https://escholarship.org/uc/item/3k96n278)
- Tracer search over buggy rules: one patent describes tracing with no buggy rules, then one, then more, to get the interpretation using the fewest. [abstract; one implementation, not necessarily Carnegie's] — [US 6634887](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/6634887)
- CBM avoids a bug library because mistakes are vast, and it flags violated principles, with hints generated from the violated constraint. [secondary] — [Alkhatlan & Kalita](https://arxiv.org/pdf/1812.09628)
- Mitrovic, Koedinger and Martin implemented a database design tutor both ways and compared them. [abstract] — [UM 2003](https://link.springer.com/doi/10.1007/3-540-44963-9_42). Kodaganallur et al. compared the paradigms, Mitrovic and Ohlsson disputed many conclusions, and the authors replied. [abstract] — [bibsonomy record](https://www.bibsonomy.org/bibtex/1766e35d0e607a4e5d65bd2e8918647a4)
- Hybrid: van der Hoek, Jeuring and Bos define constraints as properties a student's input shares with a step of a strategy, so that deviations are diagnosable when steps are combined. On quadratic equation data (n=2136), 140 teacher-coded steps all aligned with system diagnosis. [abstract] — [arXiv 2507.13652](https://arxiv.org/abs/2507.13652)
- Equivalence checking as validity: OATutor offers algebraic, numeric and exact-string checks. [read] — [OATutor](https://github.com/CAHLR/OATutor). KAS does expression and equation comparison. [abstract] — [socket.dev](https://socket.dev/npm/package/@perseus-with-complex-numbers/kas/overview/1.0.3)
- Perturbation, also called the buggy model, is widely reused. One system used 31 addition and 51 subtraction error types. [secondary] — [Alkhatlan & Kalita](https://arxiv.org/pdf/1812.09628)
- MalruleLib (January 2026) encodes 101 malrules over 498 parameterised templates as executable procedures with paired correct and malrule traces, from 67 sources. LLMs fall from 66% on direct solving to 40% on cross-template misconception prediction. [read] — [Chen, Liu & Sonkar](https://arxiv.org/abs/2601.03217)

**Comparison**

| Mechanism | Validity comes from | Bug identity | Weak point |
|---|---|---|---|
| Mal-rules in tracing | Rule match | Named by rule | Coverage, authoring |
| Perturbation schema | Correct rule plus mutation | Named by mutation | Over-generation; many unobserved bugs |
| Constraint violation | State check | Principle only | No next-step hints without extra machinery (see Gaps) |
| Search over rule applications | Reachability | Path through rules | Explosion; needs depth limit |
| Equivalence oracle | Maths | None alone | Blind to method; domain conditions |
| Strategy parsing | Grammar prefix | Buggy rule or strategy | Rigid unless interleaving is added |

### Inferences
- A sensible pipeline is: parse; test equivalence with domain tracking; if valid, attribute by bounded rule search; if invalid, search correct rules plus at most one or two mal-rules, then fall back to constraint-style messages; else say "unrecognised" honestly.
- Use the perturbation schema to propose mal-rules offline, and admit one into production only when observed in logs, which answers Sleeman's over-generation.
- A step that is valid yet unattributed should be accepted, not rejected. The Algebra Cognitive Tutor's "treat as wrong" policy is defensible only with a closed interface, and a free-entry tutor would falsely punish correct work.
- The van der Hoek result is promising but small (140 coded steps, proof of concept, on existing data), so treat it as a design lead and not as proof.

### Gaps
- I could not read how DEBUGGY searches compounds, nor Burton's 1982 chapter.
- The actual findings of Kodaganallur et al. and of Mitrovic and Ohlsson's rebuttal were not read. My table entry on next-step hints reflects general recollection of that debate and needs checking.
- "Buggy constraints" as a term: I found no source.
- MALGEN and INFER* mechanics were not read beyond one line of abstract. The suggestion that MALGEN is perturbation and INFER* is trace-based inference is what the names imply, so it needs confirmation.

## How large did rule sets get, how long did authoring take, and what maintenance problems appeared?

### Takeaway
The headline ratio is about 200-300 development hours per instruction hour for traditional tutors, and about 50-100:1 for example tracing in larger CTAT projects, and these figures are loose. Rule and library counts are small by software standards (tens to hundreds), and cost lies in coverage, testing and iteration, not raw size. MathXpert is the outlier at about 1,600 operations.

### Cited Findings
- Baseline ratios run from 200:1 (Woolf & Cunningham 1987) to 300:1 (Murray 2003). A rough estimate puts Algebra and Geometry Cognitive Tutors at 200 hours per instruction hour. [read] — [Aleven et al. 2009](https://learnlab.org/wp-content/uploads/2025/07/AlevenMcLarenSewallKoedinger2009.pdf). A wider estimate of 100-1000 hours also appears. [abstract] — [Koedinger, Aleven & Heffernan 2003](https://web.cs.wpi.edu/~nth/pubs_and_grants/papers/2003/AIEd03-AuthoringTools.pdf)
- CTAT project ratios: Whole-Number Division 107:1, an Algebra project 87:1, Stoichiometry 85:1, fractions 48:1. Small projects, of at most one hour of instruction, do not beat 200-300:1. [read] — [Aleven et al. 2009](https://learnlab.org/wp-content/uploads/2025/07/AlevenMcLarenSewallKoedinger2009.pdf)
- The authors warn the comparison is not like for like, because new projects may underestimate iteration and maintenance. [read] — [Aleven et al. 2009](https://learnlab.org/wp-content/uploads/2025/07/AlevenMcLarenSewallKoedinger2009.pdf)
- Later summary: 4-8 times the cost-effectiveness of literature estimates, at roughly 1:50 to 1:100. [read] — [Aleven et al. 2016](https://learnlab.org/wp-content/uploads/2025/07/ctat-ijaied-commentary-2014-v09-APA-6.pdf)
- SQL-Tutor: reported at over 600 or more than 650 constraints, at about 1.1 hours per constraint (a figure attributed to Mitrovic & Ohlsson 1999). [secondary; numbers vary] — [Hamburg summary page](https://nats-www.informatik.uni-hamburg.de/bin/view/User/SummaryForMitrovicOhlsson99)
- KERMIT: 88 constraints. [read] — [Mitrovic slides](https://core.ac.uk/download/35458518.pdf)
- BUGGY-line subtraction catalogue: roughly 120 to 122 bugs. [secondary] — [Deb project report](https://apps.dtic.mil/sti/pdfs/ADA255929.pdf); [Spanish review](https://ddd.uab.cat/pub/edlc/02124521v27n1/02124521v27n1p49.pdf). The library took considerable effort and confined the system to known errors. [secondary] — [Krige page](https://tecfaetu.unige.ch/staf/staf-d/krige/staf11/buggy.html)
- MathXpert: about 1,600 operations. Replacing one logic layer in the C code saved six to seven thousand lines. [read] — [AAR Newsletter](https://aarinc.org/Newsletters/051-2001-04.html); [Beeson slides](https://www.cs.ru.nl/qed20/slides/beeson-qed20.pdf)
- MalruleLib: 101 malrules, 498 templates. [read] — [Chen et al. 2026](https://arxiv.org/abs/2601.03217)
- Example-tracing strain: multiple-strategy behavior graphs reached 96 paths and over 140 variables, complexity raised the chance of mistakes and made testing slow, and the author placed this at the limit of the technique. After a suboptimal step every continuation needs its own path, so cognitive tutoring suits that freedom better. [read] — [Waalkens 2011](https://fse.studenttheses.ub.rug.nl/9549/1/AI-MHMC-2011-M.S.WAALKENS.pdf)
- Quadratic factoring without generalising mechanisms would need an intractable number of paths. [read] — [Aleven et al. 2009](https://learnlab.org/wp-content/uploads/2025/07/AlevenMcLarenSewallKoedinger2009.pdf)
- Platform churn is a real maintenance cost. CTAT moved through Java, ActionScript 3 (a large reimplementation) and HTML5/JavaScript, and moved the tracer from server to client. [read] — [Aleven et al. 2016](https://learnlab.org/wp-content/uploads/2025/07/ctat-ijaied-commentary-2014-v09-APA-6.pdf)
- A rule-based alternative: SimStudent induces rules from demonstration, was evaluated as faster than example tracing with comparable model quality, and surfaces likely misconceptions as a by-product. [abstract] — [MacLellan et al. 2014](https://tail.cc.gatech.edu/publications/maclellan-its-2014). Note also the 200-300:1 and 50-100:1 repetition in recent work. [read] — [Smith, Gupta & MacLellan](https://arxiv.org/pdf/2404.07883)

### Inferences
- Algebra is a good case for rules over example tracing. A single rule set serves unlimited generated problems, which is the point at which Waalkens' graphs broke down.
- Budget on tests, not rule count. A regression corpus of real student steps is the key maintenance asset, and Aleven's caution implies early estimates will be low.
- Keep rules in a data form that is independent of the UI, since UI layers were rewritten repeatedly at CTAT.

### Gaps
- **Unverified numbers.** The production-rule counts for the LISP tutor, geometry and Algebra Cognitive Tutor were not found. The commonly repeated "about 500 rules" and "1 rule per…" figures remain unconfirmed.
- **Unverified number.** One search summary reported "about 350 buggy rules" for a fractions domain in Jeuring's slides. I searched the extracted slide text and did not find it, so do not cite it.
- The figures "110 primitive bugs", "1,325 students" and "330 bugs" for BUGGY/DEBUGGY were not confirmed. Do not use them without the primary paper.
- ASPIRE authoring hours per constraint: not found. PRESS, LMS and PIXIE rule counts: not found.

## What are the known hard problems?

### Takeaway
All four named problems are documented, and all reduce to the fact that the system sees only one written state from a richer mental process. Mature systems manage them by narrowing input, bounding search, or accepting uncertainty, not by solving them. Sleeman's data also add a fifth: bug catalogues transfer poorly between populations.

### Cited Findings

**Multi-step jumps and combinatorial explosion**
- Grain size matters: the same line can be analysed coarsely or finely, and the choice follows instructional aims. Error-specific advice needs the fine grain plus explicit incorrect learning events. [read] — [VanLehn 2006](https://www.cs.uky.edu/~sgware/reading/papers/vanlehn2006behavior.pdf)
- The Algebra Cognitive Tutor and Andes assume multiple learning events per step. [read] — [VanLehn 2006](https://www.cs.uky.edu/~sgware/reading/papers/vanlehn2006behavior.pdf)
- Model tracing tracks consecutive steps, while constraint modelling can diagnose input when several steps are combined. A merger addresses exactly this. [abstract] — [van der Hoek et al. 2025](https://arxiv.org/abs/2507.13652)
- Andes-related gradient matching over primitive equations is one non-search answer to compound equations. [abstract] — [Springer](https://link.springer.com/article/10.1007/s40593-015-0067-7/fulltext.html)
- Sleeman's student II wrote 6X = 3X + 12 → 2X = 9 and said it happened in one step. [read] — [Sleeman 1984](https://escholarship.org/uc/item/3k96n278)

**Ambiguous diagnosis**
- In that case the line is explained by MXTOLHS plus M*X → M+X. Only interviews separated manipulative from parsing explanations, and the written trace alone did not. [read] — [Sleeman 1984](https://escholarship.org/uc/item/3k96n278)
- Cognitive Tutors "do not at any point in time entertain multiple interpretations in parallel", and disambiguate on the spot. Example-tracing tutors keep several interpretations until later input resolves them. [read] — [Aleven et al. 2009](https://learnlab.org/wp-content/uploads/2025/07/AlevenMcLarenSewallKoedinger2009.pdf)
- A fewest-buggy-rules preference is one tie-break. [abstract] — [US 6634887](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/6634887)
- Students may hold several rules and use them in one session, which Sleeman discusses as bug migration (via repair theory) or mis-generalisation. Rules inferred from 3*X = 6 → X = 6/3 might be "RHS/LHS" or "LARGER/SMALLER". [read] — [Sleeman 1984](https://escholarship.org/uc/item/3k96n278)

**Skipping steps**
- If a student skips steps and errs, an instructor may prefer the hint to target the next un-skipped step, as in VanLehn's 2-5x=12 example where the student enters x=2. [read] — [VanLehn 2006](https://www.cs.uky.edu/~sgware/reading/papers/vanlehn2006behavior.pdf)
- Andes infers the intended target for unrecognisable equations when the student asks for help. [read] — [VanLehn 2006](https://www.cs.uky.edu/~sgware/reading/papers/vanlehn2006behavior.pdf)

**Rule ordering and strategy freedom**
- Three versions of an equation tutor (strict, minor variations, multiple strategies), 57 students in grades 7 and 8: no significant difference in learning or motivation, and students mostly used the standard strategy, leaving most of the freedom unused. [read] — [Waalkens 2011](https://fse.studenttheses.ub.rug.nl/9549)
- Rewrite systems fix direction to prevent loops and lose completeness, and PRESS instead uses meta-level control. [abstract] — [Silver 1984](https://era.ed.ac.uk/handle/1842/26932)
- Grammar-like strategies make order explicit, and interleaving relaxes it. [abstract] — [Heeren & Jeuring 2011](https://ics-archive.science.uu.nl/research/techreps/repo/CS-2011/2011-016.pdf)
- Ordering also affects hint choice, since a hint should conform to instructor-preferred paths. [read] — [VanLehn 2006](https://www.cs.uky.edu/~sgware/reading/papers/vanlehn2006behavior.pdf)

**Population drift and catalogue limits**
- The LMS database diagnosed most difficulties of 15-year-olds, but with 24 14-year-olds a high percentage of errors went undiagnosed. Students also regress under cognitive load, and errors divide into manipulative, parsing, execution/clerical and random. [read] — [Sleeman 1984](https://escholarship.org/uc/item/3k96n278)
- About 40% of students were consistently buggy, which implies the rest are not fully captured by a stable bug. [secondary] — [Alberta monograph summary](https://mathteachers.ab.ca/wp-content/uploads/2020/05/Monograph-No.-7-April-1982-127-140-Recent-Advances-in-Mathematics-Education_-Ideas-and-Implications.pdf)

### Inferences
- Do not chase full free search for multi-step matching. Check validity by oracle, then try bounded compositions (depth 2-3), and otherwise accept the step with a "show me your working" prompt.
- Keep a set of live hypotheses across steps instead of committing to a bug from one line. Report only when evidence recurs. This imports the example-tracer's multiple-interpretation property into a rule system and matches evidence on bug instability.
- Do not over-invest in rare strategies at first. Waalkens suggests a standard path with minor variants captures most use, though n=57 in a short summer programme is thin.
- Ask rather than guess. Sleeman needed interviews to disambiguate, so a one-line question to the student is the cheap equivalent, and it can be chosen to split the competing hypotheses.
- Slips are not bugs. Sleeman's "execution/clerical" and "random" classes, plus load effects, argue against labelling a student after one error.

### Gaps
- No quantified branching factors or tracer timings were found for algebra model tracing.
- Empirical accuracy of bug diagnosis (inter-rater or against interviews) was not found. Payne & Squibb 1990, the main quantitative mal-rule study, was not readable: [record](https://researchr.org/publication/PayneS90/bibtex).
- Whether error-specific messages improve learning over flag feedback plus hints is a key design question that this pass did not resolve. Anderson et al. 1995 probably addresses it, but I could not read it.
- The "Algebra Cognitive Tutor disambiguates" account is via Aleven, citing Anderson 1993, not read directly.

## Is there open-source code worth studying?

### Takeaway
Yes. For algebra specifically, Ideas (Apache-2.0, maintained) is the best study target, followed by mathsteps (Apache-2.0, archived) for step narration. Andes (GPL/LGPL, Common Lisp) is the only substantial solution-graph tutor found with public code. CTAT is free to use but is not open source.

### Cited Findings

| Project | Licence | Language | State | Study it for |
|---|---|---|---|---|
| [ideas-edu/ideas](https://github.com/ideas-edu/ideas) | Apache-2.0 ([Hackage](https://hackage.haskell.org/package/ideas)) | Haskell | 1.9.1, Sept 2026 | Strategy language, feedback services |
| [ideas-math](https://hackage.haskell.org/package/ideas-math-1.0) | "LicenseRef-GPL" ([Stackage](https://www.stackage.org/package/ideas-math)) | Haskell | Latest listed 1.2 | Rules for fractions and polynomial equations |
| [google/mathsteps](https://github.com/google/mathsteps) | [Apache-2.0](https://github.com/google/mathsteps/blob/master/LICENSE) | JavaScript | Archived 2024 | Change types, substeps |
| [bvds/andes](https://github.com/bvds/andes) | GPL-3.0 and LGPL-3.0 | Common Lisp (inferred) | 6,171 commits | Solution graph generator, algebra, help |
| [Khan/perseus](https://github.com/Khan/perseus) | MIT | TypeScript monorepo (assumed) | Active, no outside contributions | KAS, math input |
| [Khan/khan-exercises](https://github.com/Khan/khan-exercises) | MIT framework; exercises CC BY-NC-SA 3.0 | JS/HTML | Archived 2021 | Old templates only |
| [CAHLR/OATutor](https://github.com/CAHLR/OATutor) | MIT code; content CC BY 4.0 | JS | Active | Step and BKT schema, JSON content |
| [AL_Core](https://github.com/apprenticelearner) | MIT | Python/notebooks | Oct 2025 | Learned skills, HTN approach |
| [sympy_gamma](https://github.com/sympy/sympy_gamma) | LICENSE file present, type not shown | Python | 868 commits | Step rendering in `intsteps.py` |
| [CMUCTAT/CTAT](https://github.com/CMUCTAT/CTAT/blob/master/LICENSE.md) | Noncommercial research only; no modification, reverse engineering or source access | n/a | Public repo of examples and docs | Do not reuse |
| MalruleLib | Paper CC BY 4.0; code licence unconfirmed | Unknown | Jan 2026 | Mal-rule inventory: [arXiv](https://arxiv.org/abs/2601.03217) |

- Ideas' uses include the Freudenthal environment, MathDox, ActiveMath and LogEx. [abstract] — [Hackage ideas-math](https://hackage.haskell.org/package/ideas-math-1.0)
- OATutor's step model: steps with hints and scaffolds, KCs in `skillModel.json`, BKT parameters per KC. [read] — [OATutor](https://github.com/CAHLR/OATutor)
- Apprentice Tutor Builder uses an HTN with operators and condition learning. [read] — [Smith, Gupta & MacLellan](https://arxiv.org/pdf/2404.07883)
- Conflict: one paper calls Lynnette open source, while CTAT's licence bars modification and gives no source. [read] — [Borchers 2025](https://arxiv.org/pdf/2504.05570); [CTAT licence](https://github.com/CMUCTAT/CTAT/blob/master/LICENSE.md). The README says only that tools are free for academic and research use. [read] — [CMUCTAT/CTAT](https://github.com/CMUCTAT/CTAT)

### Inferences
- GPL components (Andes, ideas-math) are safe to read for ideas, but copying rules into a closed product would raise licence questions. Apache-2.0 and MIT sources are the safe route for reuse.
- For a commercial or closed product, CTAT should not be a dependency.
- Mal-rule inventories are facts about student behaviour. Reimplementing from papers (Sleeman, Payne & Squibb, MalruleLib's sources) avoids licence dependence on any one code base. This is an inference and not legal advice.

### Gaps
- No public source found for PRESS, LMS, PIXIE, BUGGY, DEBUGGY, MathXpert, SQL-Tutor or ASPIRE.
- Lynnette's own source and licence were not located.
- SymPy (widely reported as BSD) and Maxima (widely reported as GPL) licences were not fetched in this session. Confirm before relying on them.
- KAS's own licence was not separately confirmed. It would presumably follow Perseus if it lives there.
- Last-commit dates for bvds/andes and sympy_gamma were not shown on the pages fetched.

## Which approaches fit Prolog particularly well, and were any tried in Prolog or Lisp?

### Takeaway
PRESS proves Prolog can carry the solver and control layer for A-level equation solving. I found no Prolog tutor with a mal-rule student model for algebra. Lisp has much the longer tutoring record (Andes, SQL-Tutor constraints). Prolog's fit is strongest for rewrite rules with tagged mal-rules, search bounded by mal-rule count, and strategy grammars.

### Cited Findings
- PRESS is Prolog by name and design, with object-level algebra and meta-level control as separate theories. [abstract] — [Sterling et al. 1982](https://link.springer.com/chapter/10.1007/3-540-11607-9_13)
- The meta-level search space is usually much smaller, and PRESS and LP show two-level programs for solving and for learning methods. [abstract] — [Silver 1984](https://era.ed.ac.uk/handle/1842/26932)
- MathXpert was rewritten in C from 1990, and an earlier form of its logic was written directly in C. [read] — [Beeson slides](https://www.cs.ru.nl/qed20/slides/beeson-qed20.pdf); [Beeson's page](https://www.cs.sjsu.edu/~beeson/Papers/mppubs.html). The language before that was not confirmed.
- Lisp: Andes (`.cl` and `.asd`). [abstract] — [bvds/andes](https://github.com/bvds/andes). SQL-Tutor's constraints as LISP fragments. [abstract] — [Hamburg thesis](https://nats-www.informatik.uni-hamburg.de:443/pub/INCOM/Literatur/phd_0301.pdf). The LISP tutor's domain was Lisp itself. [abstract] — [Anderson et al.](https://apps.dtic.mil/sti/pdfs/ADA312246.pdf). Maxima, where tracing uses Lisp's trace facility. [abstract] — [Maxima list, 2008 thread](https://maxima.sourceforge.io/ext/list_archives/2008/msg03970.html)
- Prolog in ITS generally: Fung's 1989 thesis models novice misconceptions about Prolog control flow using formal semantics, arguing diagnosis can go beyond mal-rules and bug catalogues. That is a Prolog-teaching tutor; the implementation language was not confirmed. [abstract] — [Open University](https://oro.open.ac.uk/54182)
- The strategy language is grammar-like, and recognition is parsing. [abstract] — [Heeren, Jeuring & Gerdes](https://cs.ou.nl/members/bastiaan/StrategiesForExercisesJournal.pdf)
- The McArthur, Stasz and Hotta algebra tutor uses an embedded algebra expert system with misconception inference. Language not confirmed. [abstract] — [RAND N-2595](https://www.rand.org/pubs/notes/N2595.html)

**Fit map (my judgement)**

| Design element | Prolog fit | Why |
|---|---|---|
| Rewrite rules, mal-rules as clauses | High | Unification over terms; a rule fact can carry name, skill and hint data |
| Search bounded by mal-rule count | High | Iterative deepening fits backtracking directly |
| Rule trace as explanation | High | Meta-interpreters return the proof, which becomes the attribution |
| Strategy grammars | High | DCG-style recognition resembles Ideas' parsing view |
| Meta-level control (PRESS) | High | Meta-predicates select method; two-level programs are idiomatic |
| Multiple live hypotheses | High | `findall`-style solution sets are natural |
| Constraints as (Cr, Cs) | High | Two goals over a term |
| Side conditions, infer-refute-assume | Medium | Natural for logic, but needs an inequality reasoner |
| Exact equivalence oracle | Medium | Needs a normaliser; a numeric test or external CAS may be simpler |
| Commutative-associative matching | Medium-low | Plain unification does not handle it, so flattening and canonical forms are needed |
| Loops in bidirectional rewriting | Medium | Requires tabling or explicit visited sets |
| Knowledge tracing, UI, parsing of messy input | Low | Better placed outside the Prolog core |

### Inferences
- The best match is a Prolog core with three separate layers: rules (object level), strategy and control (meta level, in the PRESS sense), and diagnosis (a meta-interpreter over rules plus mal-rules, in the style of a tracer).
- Associative-commutative normalisation is the likely hidden cost. It should be built first, since every matching decision rests on it.
- The historic lack of Prolog tutors looks more like an accident of who built tutors (Anderson's group and Lisp, later Jess, Java and JS) than a technical verdict. This is inference and I found nothing stating it.
- Prolog does not remove the true cost centres: coverage, data and pedagogy.

### Gaps
- LMS and PIXIE implementation languages were not confirmed, and neither were the languages of BUGGY and DEBUGGY.
- TDK's host language was not confirmed, though it was probably Lisp.
- PRESS performance figures and code size were not read, because the Edinburgh PDF is a scan and OCR was unavailable. The PDF is in [ERA](https://era.ed.ac.uk/handle/1842/4475).
- Tabling and CLP behaviour for this workload was not tested. The fit map is judgement, not a benchmark.
- Prolog algebra tutors may exist in non-indexed 1980s-90s work. Absence here means only that this pass did not find one.
