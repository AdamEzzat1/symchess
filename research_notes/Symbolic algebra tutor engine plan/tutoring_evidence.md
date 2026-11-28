# What evidence says makes step-by-step algebra tutoring software effective

Notes current to 31 October 2026. Evidence tags used throughout:

- **[META]** meta-analysis or systematic review
- **[RCT-field]** randomised, normal school use, independent evaluator
- **[RCT-platform]** randomised inside a live platform, usually run by the platform's own researchers
- **[LAB/in-vivo]** short experiment, often researcher-built measures
- **[OBS]** observational or correlational
- **[VENDOR]** vendor-authored or vendor-promoted
- **[PREPRINT]** not peer reviewed
- **[2ND]** I read this through a secondary source, not the original

Access limits: VanLehn 2011, Pane 2014, Roschelle 2016, Kulik & Fletcher 2016, Sleeman 1989 and Booth 2014 full texts were paywalled or blocked. Their figures below come from abstracts, WWC records, or peer papers that quote them, and are tagged [2ND]. I read Ma 2014, Leite 2025, Israni 2018, Shute 2008, Gurung 2023 and the WWC 2016 report directly. Many other items were seen only as search summaries, so check their URLs before quoting them in a final report. The search tool did not always tie a claim to one link.

## 1. Meta-analyses: real effect size of step-based vs answer-based tutoring, and how it shrinks

### Takeaway
Step-based tutoring beats answer-only feedback in short studies against weak controls (about d 0.76 vs 0.31 against no tutoring). Against ordinary classroom teaching, on standardized tests, over a full year, a realistic expectation is about g 0.1 to 0.25, and some reviews cannot distinguish it from zero. A builder should plan around that smaller number.

### Cited Findings

**VanLehn 2011 (Educational Psychologist) [META, 2ND]**
- Against no tutoring: step-based d = 0.76, substep-based d = 0.40, answer-based d = 0.31 — [Leite et al. 2025, quoting VanLehn](https://arxiv.org/abs/2511.04997). The step-based figure rests on 28 effects, 68% reliable — [VanLehn slides](https://quality.mit.edu/files/2012/01/Quality-Symposium-Kurt-VanLehn.pdf).
- Human tutoring was d = 0.79 against no-treatment controls, far below Bloom's two sigma. VanLehn attributed Bloom's larger figure to combining tutoring with mastery learning. He found no difference among human, step-based and substep-based tutoring, but all beat answer-based — [Ma et al. 2014](https://www.cs.uky.edu/~sgware/reading/papers/ma2014intelligent.pdf).
- Limits: VanLehn included only individually randomised experiments and excluded cluster trials. His "no tutoring" control was mainly students reading text and solving problems without feedback, not classroom teaching — [Leite et al. 2025](https://arxiv.org/abs/2511.04997). So 0.76 is not an estimate of what schools would see.

**Ma, Adesope, Nesbit & Liu 2014 (J. Educ. Psych.) [META]**
- 107 effect sizes, 14,321 participants, all study designs admitted. ITS beat large-group teaching (g = .42), non-ITS computer instruction (g = .57) and textbooks or workbooks (g = .35). No significant difference from individual human tutoring (g = -.11) or small-group instruction (g = .05) — [Ma et al. 2014](https://www.cs.uky.edu/~sgware/reading/papers/ma2014intelligent.pdf).
- Positive effects held "whether or not the ITS provided feedback or modeled student misconceptions" — [same](https://www.cs.uky.edu/~sgware/reading/papers/ma2014intelligent.pdf). This is a between-study comparison, not a test of the feature.
- Mathematics ITS g = 0.35 — [Leite et al. 2025, quoting Ma](https://arxiv.org/abs/2511.04997).
- Quality issue: 44.9% of studies did not report attrition, and all designs were included — [Leite et al. 2025](https://arxiv.org/abs/2511.04997).

**Kulik & Fletcher 2016 (Rev. Educ. Res.) [META, 2ND]**
- 50 controlled evaluations; median effect 0.66 SD, 50th to 75th percentile — [abstract](https://www.ida.org/research-and-publications/publications/all/e/ef/effectiveness-of-intelligent-tutoring-systems-a-meta-analytic-review).
- 0.73 on local measures but only 0.13 on standardized measures; step-based 0.60 vs substep-based 0.63 against regular instruction — [Leite et al. 2025](https://arxiv.org/abs/2511.04997). This single contrast is the clearest illustration of measure-driven shrinkage.
- Baseline equivalence rule was lenient at 0.5 SD, against 0.05 to 0.25 for WWC — [Leite et al. 2025](https://arxiv.org/abs/2511.04997).

**Steenbergen-Hu & Cooper 2013 (J. Educ. Psych.) [META]**
- K-12 maths, 26 reports, 34 samples, 1997-2010. Average effects g = 0.01 to 0.09: "no negative and perhaps a small positive effect." Larger for interventions under one school year, and for general students than low achievers — [record](https://scholars.duke.edu/publication/1004939).
- Significant on course-specific tests but not standardized tests — [Ma et al. 2014](https://www.cs.uky.edu/~sgware/reading/papers/ma2014intelligent.pdf).
- Fixed-effects by level: elementary g = 0.41, middle 0.09, high school -0.09; low achievers g = -0.18 vs general samples 0.04 — [Leite et al. 2025](https://arxiv.org/abs/2511.04997).

**Steenbergen-Hu & Cooper 2014 (college) [META, 2ND]**
- 39 studies, g = .35 overall, and a non-significant g = -.25 from three studies comparing against human tutoring — [Ma et al. 2014](https://www.cs.uky.edu/~sgware/reading/papers/ma2014intelligent.pdf).

**Leite et al. 2025 [META, PREPRINT, strongest design filter]**
- Only studies meeting WWC standards, US K-12, experimental, control always classroom instruction: 18 studies, 77 effects, 11 ITS, g = 0.271 — [Leite et al. 2025](https://arxiv.org/abs/2511.04997).
- Shrinkage inside this one dataset — [same](https://arxiv.org/abs/2511.04997):

| Moderator | Smaller effect | Larger effect |
|---|---|---|
| Test type | Standardized g = 0.200 | Researcher-made g = 0.483 (not significant) |
| Timing of test | End of year g = 0.155 | Immediately after g = 0.460 |
| Duration | Over 6 months g = 0.110 | 2 weeks to 3 months g = 0.449 |
| Subject | Maths g = 0.253 | Reading g = 0.323 |
| Setting | Rural g = 0.146 | Urban g = 0.298 |

- Only two studies focused on high school, so generalisation to older students is limited — [same](https://arxiv.org/abs/2511.04997).

### Inferences
- The same technology gives about 0.76 in a VanLehn comparison, 0.25 in a strict maths review, and 0.1 to 0.2 on year-long standardized outcomes. Most of the drop comes from a stronger control, a broader test and longer duration, not from the software getting worse.
- VanLehn's step-versus-answer gap is the best-supported design claim for this project. No large field RCT I found directly randomises step-based against answer-based feedback in algebra, so it remains a lab-level contrast.
- The "interaction plateau" (substep no better than step) suggests a first version need not go finer than the natural step of an equation solution.

### Gaps
- I could not read VanLehn 2011 itself. The figures come from quoting papers and his own slides.
- Leite 2025 is an arXiv preprint and its publication status is unconfirmed. Its reported SE looks small relative to the moderator CIs, and fail-safe N is a weak bias test.
- Older meta-analyses mostly use fail-safe N as well, which does not rule out publication bias. Modern bias-corrected estimates for ITS were not found.

## 2. Large randomised trials: Cognitive Tutor Algebra / MATHia and ASSISTments

### Takeaway
Cognitive Tutor Algebra I is the largest trial: nothing in year 1, about +0.2 SD in year 2 in high schools, and the WWC calls the overall algebra evidence "mixed." ASSISTments, a much simpler immediate-feedback homework system, got about +0.18 in Maine and about +0.1 long-term in a larger North Carolina replication. A simple system matched a sophisticated one at much lower cost.

### Cited Findings

**Pane, Griffin, McCaffrey & Karam 2014 (RAND; EEPA 36(2)) [RCT-field]**
- Design: matched pairs of schools randomised, 7 states, 73 high schools and 74 middle schools, about 18,700 high school and 6,800 middle school students; a different cohort each year — [Israni et al. 2018](https://arxiv.org/pdf/1802.08616).
- Result: significant positive effect in high schools in year 2 but not year 1 — [Israni et al. 2018](https://arxiv.org/pdf/1802.08616). Year 2 size about one fifth of an SD — [same](https://arxiv.org/pdf/1802.08616). Middle school year 2 gain was similar in size but not significant — [secondary summary](https://www.evidenceforessa.org/?p=637) (URL attribution unverified).
- Support was limited to what is typically provided outside an experiment, so usage reflects real practice — [Israni et al. 2018](https://arxiv.org/pdf/1802.08616). It tested a blended curriculum, textbook plus software, so the effect cannot be attributed to the software alone: three periods a week are spent on textbook-based class activities — [WWC 2016](https://ies.ed.gov/ncee/wwc/Docs/InterventionReports/wwc_cognitivetutor_122116.pdf).
- Current WWC record: high school arm meets standards without reservations (reviewed May 2026). The page's middle school reviews conflict: one meets standards, one does not because of cluster equivalence, and effect is indeterminate — [WWC study 82101](https://ies.ed.gov/ncee/WWC/Study/82101).
- The same WWC page shows means of 0.08 vs -0.08 at 2 years and marks them not significant, while the heading says a significant positive effect was found — [WWC study 82101](https://ies.ed.gov/ncee/WWC/Study/82101). This looks like an internal inconsistency, and it differs from the journal's reported significance. Do not resolve it by quoting one side.

**WWC 2016 intervention report [META, government]**
- Cognitive Tutor Algebra I: mixed effects on algebra (5 studies, 12,182 students, average +4 percentile points, range -7 to +19), no discernible effects on general maths (1 study, 658 students). Cognitive Tutor Geometry: potentially negative (1 study, 669 students, -8) — [WWC 2016](https://ies.ed.gov/ncee/wwc/Docs/InterventionReports/wwc_cognitivetutor_122116.pdf).
- Pane 2010 geometry: statistically significant negative difference on the district geometry measure — [same](https://ies.ed.gov/ncee/wwc/Docs/InterventionReports/wwc_cognitivetutor_122116.pdf).
- A 2009 WWC report had rated Algebra I "potentially positive" on one study — [WWC 2009](https://webarchive.library.unt.edu/web/20090807171837/http://ies.ed.gov/ncee/wwc/pdf/wwc_cogtutor_072809.pdf). This older claim was later weakened.

**Vendor material [VENDOR, OBS]**
- Carnegie Learning's 2021 announcement that more MATHia workspaces predicted better later Algebra I performance is correlational and promotional — [press release](https://www.businesswire.com/news/home/20210721005130/en/Carnegie-Learning-Announces-New-3rd-Party-Study-Indicating-That-MATHia-Leads-to-Better-Performance-in-Algebra). Treat as usage correlation, not efficacy.

**Roschelle, Feng, Murphy & Mason 2016 (AERA Open) [RCT-field]**
- Randomised field trial, about 2,850 seventh graders in Maine — [DOAJ record](https://doaj.org/article/dc037532ddfe4002a568a5f14411e4f1). WWC: 2,728 students, meets standards without reservations, low attrition — [WWC](https://ies.ed.gov/ncee/wwc/Study/86375).
- Effect size 0.18 on end-of-year state maths test — [WestEd](https://wested.org/?p=6687).

**North Carolina replication (Feng et al., IES R305A170641) [RCT-field]**
- 63 schools, 32 treatment, 2018-19 and 2019-20, grade 7 — [WestEd](https://wested.org/?p=6687). Spring 2020 state test cancelled by COVID, so an online readiness test was used — [IES](https://ies.ed.gov/use-work/awards/efficacy-assistments-online-homework-support-middle-school-mathematics-learning-replication-study); [openICPSR](https://openicpsr.org/openicpsr/project/183645/version/V1/view).
- Long-term follow-up: significant effect one year after the programme, end of grade 8, effect size 0.1 — [WestEd](https://wested.org/?p=6687). Arnold Ventures frames this as about 31% of the expected annual gain — [Arnold Ventures](https://www.arnoldventures.org/stories/a-replication-randomized-controlled-trial-rct-of-assistments-an-online-study-tool-to-improve-student-math-outcomes-in-seventh-grade).
- Sources disagree on which test underlies the headline number (state EOG vs readiness test). I could not resolve this. The WestEd press material came from the evaluator.
- Long-term effects in the Maine study too: positive effect on grade 8 state scores one year later — [Murphy et al. 2020 summary](https://par.nsf.gov/biblio/10425035).

### Inferences
- Both programmes land in the 0.1 to 0.2 band, which is a good result for a whole-course or homework intervention, not a disappointing one.
- ASSISTments implies that immediate correctness feedback, a hint or answer path, and teacher reports capture much of the value. This is a design inference, since no trial has isolated these components.
- The year 1 null plus year 2 gain in Pane suggests teachers need time to adapt, so a first-year evaluation of a new tutor may understate value. Israni et al. note the year 2 usage had more departures from the intended curriculum, which complicates any simple story.

### Gaps
- Exact Pane figures by year and stratum were not read from the paper. From memory the high school values are about -0.10 and +0.20, but I could not verify them. One secondary source gives 0.18 ± 0.12 and calls the test TerraNova, while WWC names the CTB/McGraw-Hill Algebra Proficiency Exam.
- I found no independent large RCT of the current MATHia product after 2014. Pane tested a roughly 2007-2010 version.
- Roschelle's finding that low-prior students benefited more is my recollection, not verified here. I could not open the AERA Open paper (HTTP 403).
- Koedinger et al. 1997, the often-quoted early high result, was not retrieved, so I cannot give its numbers.

## 3. What feedback should do: timing, hints vs worked examples, gaming, assistance dilemma, productive failure

### Takeaway
For procedural algebra practice, give immediate step feedback and let the student fix the error. Use worked examples, especially faded ones, early on and for novices. Offer graded hints but expect heavy misuse, and do not expect teaching help-seeking to raise learning. Productive failure has big headline numbers but is a whole-lesson sequence, not a feedback policy.

### Cited Findings

**Feedback in general**
- Wisniewski, Zierer & Hattie 2020 [META]: 435 studies, d = 0.48 overall, with strong variation by information content. Feedback is not a uniform treatment — [Frontiers](https://www.frontiersin.org/articles/10.3389/fpsyg.2019.03087/text).
- Shute 2008 [META-like narrative]: studies on the type and amount of feedback information have "inconsistent results," and long or complicated feedback may simply be ignored — [Shute 2008](https://myweb.fsu.edu/vshute/pdf/shute%202008_b.pdf).

**Timing**
- Corbett & Anderson 2001 [LAB]: in the ACT Programming Tutor, with four conditions, immediate feedback with forced correction gave the most efficient learning. It is a college programming study, not algebra — [Shute 2008](https://myweb.fsu.edu/vshute/pdf/shute%202008_b.pdf).
- Kehrer, Kelly & Heffernan 2013 [RCT-platform, small]: seventh graders, crossover design; immediate homework correctness feedback beat next-day feedback, 12% more learned, effect size 0.37. Sample given as 61 or 65 depending on source — [ASSISTments evidence page](https://www.assistments.org/evidence-of-impact). Developer-affiliated authors.
- Fyfe & Rittle-Johnson 2016 [LAB]: second graders. Feedback helped low-knowledge children, and feedback during solving lowered later performance for children who already knew how — [Chalkbeat report](https://www.chalkbeat.org/tennessee/2015/6/11/21092283/study-feedback-doesnt-always-help-students). This is an expertise-reversal warning, though in a younger group.
- Hattie & Timperley 2007 reported inconsistent timing results — [Wisniewski et al. 2020](https://www.frontiersin.org/articles/10.3389/fpsyg.2019.03087/text).

**Hints, scaffolds and worked examples**
- Leite 2025 [META, PREPRINT]: just-in-time hints g = 0.337 (not significant), worked-out examples g = 0.324, on-demand hints g = 0.316; worked examples ranked the most influential moderator in MetaForest — [Leite et al. 2025](https://arxiv.org/abs/2511.04997). Correlational across studies, not a causal test.
- Faded worked examples inside a Cognitive Tutor improved learning over tutored problem solving alone (Schwonke 2007; Renkl and colleagues) [LAB/in-vivo, 2ND] — [Salden/Aleven paper](https://escholarship.org/content/qt9dk851ck/qt9dk851ck.pdf?t=op2myw).
- Expertise reversal: worked examples lose their value or become worse than problem solving for high prior-knowledge learners — [same search record](https://escholarship.org/content/qt31r4s7c7/qt31r4s7c7.pdf?t=op2jy0).
- Razzaq & Heffernan 2006 [RCT-platform]: scaffolding questions vs hints with the same information. Scaffolds did better, not always significantly — [record](https://unpaywall.org/10.1007%2F11774303_63).
- AlgebraByExample [RCT-field-like, developer-reported]: 300+ classrooms, 130+ teachers, 6,000+ students, random assignment of classes and students. Worked examples with prompts replaced about half of practice problems. About 10 percentage points on conceptual knowledge for struggling students, 4 points on procedural, 7 points on released state items. No standardized effect sizes on the page — [SERP](https://serpinstitute.org/algebra-by-example/research).
- WWC algebra practice guide (Star et al. 2015): solved problems rated **minimal** evidence, partly because studies were mostly outside regular classes and brief; algebraic structure **minimal**; choosing among alternative strategies **moderate** — [WWC guide](https://ies.ed.gov/ncee/wwc/practiceguide/20); [summary](https://ies.ed.gov/ncee/wwc/Docs/practiceguide/wwc_algebra_summary_072115.pdf).

**Hint abuse and gaming**
- Geometry Cognitive Tutor log study: hint abuse on 36% of actions, or 14% when counting rapid successive hints as one — [Help abuse wiki](https://learnlab.org/research/wiki/index.php/Help_abuse).
- Baker et al. 2004 [OBS]: gaming correlated with post-test as strongly as prior knowledge and general achievement, and more strongly than other off-task behaviours — [CHI 2004](https://hci.rwth-aachen.de/materials/conferences/CHI2004/1p383.pdf).
- Weakened later: in algebra tutor experiments a validated gaming detector was not associated with reduced learning, questioning the detector's validity — [2023 UMUAI record](https://api.crossref.org/works/10.1007%2FS11257-023-09362-1).
- Aleven et al. 2016 [classroom experiment]: Help Tutor feedback made help use more deliberate, even after feedback stopped, but did not improve domain learning — [IJAIED record](https://ouci.dntb.gov.ua/works/4NbWrj84).
- Gamification did not consistently mitigate gaming — [JEDM](https://distantreader.org/stacks/journals-ojs/jedm/jedm-768.htm).
- Proactive hints requiring partial student work reduced gaming potential — [search-surfaced paper, possibly Maniktala et al.](https://arxiv.org/pdf/2010.04124) (URL attribution unverified).

**Assistance dilemma**
- Koedinger & Aleven 2007 frame when and how to help: too much gives shallow processing, too little gives frustration — [Maniktala et al., summarising](https://arxiv.org/pdf/2010.04124). Koedinger, Booth & Klahr 2013 estimate a huge instructional design space (technique, dosage, timing) and argue that the best choice depends on the learning function — [Science paper](https://www.cmu.edu/dietrich/psychology/pdf/klahr/PDFs/Instructional%20Complexity.pdf).

**Productive failure**
- Sinha & Kapur 2021 [META]: 53 studies, 166 comparisons, problem-solving-before-instruction vs the reverse, g = 0.87 after bias correction, but favouring I-PS for younger learners (grades 2-5) and domain-general skills — [record](https://www.x-mol.com/paper/1406031499744456704). Quasi-experiments favoured PS-I. It compares order, not direct instruction vs nothing.
- An earlier meta-analysis gave 0.43 [0.19, 0.68] — [Frontiers](https://frontiersin.org/articles/10.3389/feduc.2022.956416/pdf).
- Loibl, Roll & Rummel 2017 reviewed 21 studies with widely varying effects — [Sinha & Kapur](https://link.springer.com/content/pdf/10.1007/s11251-020-09504-7.pdf). Cook 2017 found worked examples before instruction beat productive failure for undergraduates; Glogger-Frey 2017 found invention better for transfer — same review.

### Inferences
- Default policy: flag a wrong step immediately, require the student to correct it, and keep messages short.
- A hint ladder of nudge, then rule, then bottom-out answer matches practice in these systems, but the evidence for the ladder is design tradition, not comparative trials. Add a brief delay or attempt requirement to reduce rapid-clicking.
- Do not build a meta-cognitive help tutor in version 1.
- Productive failure belongs to lesson design with teacher consolidation. A self-paced step tutor should not take this g 0.87 as a reason to withhold feedback, since that outcome comes from a different kind of intervention.

### Gaps
- No field RCT directly compares immediate vs delayed step feedback in school algebra at scale.
- Metcalfe and Mullet's work on delayed feedback was not retrieved. The claim that delay helps transfer is unverified here.
- The Schwonke/Renkl attribution rests on a citing paper's summary. McLaren's comparison of examples vs tutored problems was not retrieved.
- The URLs for expertise reversal were surfaced by search and not opened in full.

## 4. Does explicitly diagnosing a misconception beat simply telling the correct step?

### Takeaway
Mostly no, on learning outcomes. Sleeman's three studies found error-specific remediation no better than reteaching, and modern ASSISTments RCTs of buggy messages on one-step equations found nulls. The newest platform result is a small gain on next-problem correctness from teacher-written wrong-answer feedback. Diagnosis earns its place by selecting practice, by being explainable, and by supporting teachers, not by a proven learning boost.

### Cited Findings

**Sleeman, Kelly, Martinak, Ward & Moore 1989 (Cognitive Science) [experiments with human tutors, 2ND]**
- Three studies compared error-specific or model-based remediation (MBR) with reteaching in algebra. Both beat no tutoring, but MBR was not more effective than reteaching — [Shute 2008](https://myweb.fsu.edu/vshute/pdf/shute%202008_b.pdf).
- Abstract conclusion: for remediation in algebra taught procedurally, "classical" CAI would be as effective as an ITS — [Wiley record](https://onlinelibrary.wiley.com/doi/abs/10.1207/s15516709cog1304_3). Results were discussed in terms of error stability — [Shute 2008](https://myweb.fsu.edu/vshute/pdf/shute%202008_b.pdf).
- Caveats: human tutors, high school students, procedural instruction. It says less about conceptual misconceptions.

**Modern replications in spirit**
- Selent & Heffernan 2015 (AIED) [RCT-platform]: two large RCTs in ASSISTments of reactive buggy messages on common wrong answers in one-step equations, as 20-30 second videos and as large colour-coded text. Both null — [chapter](https://www.springerprofessional.de/when-more-intelligent-tutoring-in-the-form-of-buggy-messages-doe/2469662). This is the closest modern analogue to this project.
- Selent & Heffernan 2014 [RCT-platform]: machine-learned buggy messages reduced hint use, which is a behaviour change, not shown as learning — [WPI thesis](https://digital.wpi.edu/downloads/mw22v874n?locale=fr).
- Gurung et al. 2023 (L@S) [RCT-platform]: 20,044 students on 1,387 problems; 14,672 students made at least one common wrong answer. Randomised 90:10 at problem level, feedback vs none. Teacher-written feedback raised next-problem correctness within the same skill, with a weaker effect across different skills. Top wrong answers were consistent over five years. The authors say the work does not explain the mechanisms producing the errors — [Gurung et al. 2023](https://par.nsf.gov/servlets/purl/10417271). Control is no feedback, not reteaching, so this is not a Sleeman-style contrast. The outcome is short-term.
- Demedts et al. 2025 (J. Comput. Assist. Learn.) [RCT, classroom game, n = 197 grade 4]: explanatory adaptive feedback improved correctness more than corrective feedback, but misconception errors fell in neither version — [record](https://imec-publications.be/handle/20.500.12860/58927). Fractions, not algebra.
- Berkeley code-tracing hints study, ITiCSE 2018 [experiment, university]: insufficient evidence that hints based on a misconception model improved post-test; authors suggested reteaching may help more — [ITiCSE 2018](https://people.eecs.berkeley.edu/~ksteph/pubs/iticse2018hints.pdf). Out of domain.

**Counter-evidence**
- Baffes 1994 thesis: automatically generated student-model feedback beat simple reteaching on a post-test (not school algebra, unreplicated) — [abstract](https://www.cs.utexas.edu/~csed/local/abstract/baffes.html).
- Booth et al. 2013 [in-vivo, Algebra I]: self-explaining incorrect worked examples, alone or with correct ones, may especially help conceptual understanding — [abstract record](https://searchworks.jioinstitute.edu.in/articles/asx__85020312). Barbieri & Booth 2020: incorrect examples as good as correct ones and especially helpful for low prior knowledge — [search record](https://informahealthcare.com/doi/ref/10.1080/10508406.2019.1573428). These target misconceptions by teaching about the error, not by diagnosing an individual student.
- Middle school erroneous-example study, n = 208: error-correction group judged their own answers better, while the problem-solving group reported more satisfaction — [DFKI record](https://www.dfki.de/web/forschung/projekte-publikationen/publikation/8598) (page blocked; URL attribution from search).
- 2026 preprint argues correctness-based systems can reinforce misconceptions when flawed reasoning yields right answers — [arXiv 2606.23205](https://arxiv.org/pdf/2606.23205) [PREPRINT, argument, experiments unverified]. Relevant to the case of method-validity checks, not answer checks.

**Stability**
- VanLehn's "bug migration" work showed students' errors were not stable — [Repair Theory summary](https://learningdiscourses.com/discourse/repair-theory) (secondary). Unstable bugs would undercut telling a student they hold a stable misconception.

### Inferences
- Reasonable rule: recognise the error, but spend words on what to do, for example "When you move a term across the equals sign, its sign changes." Name the error only briefly. This keeps the explainability goal at little cost, since the diagnosis is logged anyway.
- Message quality may matter. Selent's nulls came from wrong answers on simple one-step items, and Gurung's positive result came from teacher-written content across grades 6-8. Also different outcomes, so this is a hypothesis, not a finding.
- Treat a bug library as a high-precision classifier for common errors only. Everything else falls back to reteaching the correct rule. Payoff is highest for teacher dashboards and for choosing next problems.
- Worked incorrect examples are a better-evidenced use of the same bug knowledge than personalised diagnosis messages.

### Gaps
- I could not read the Sleeman paper's effect sizes. The verbatim abstract line was reached via search and the result statement via Shute.
- No trial was found in school algebra that randomises misconception-naming feedback against correct-step feedback with a delayed test. This is the key missing study, and a tutor with A/B logging could run it.
- McArthur, Stasz & Zmuidzinas was not found, so I do not cite it. Gurung's effect size was not extracted in full.
- I found no RCT of Eedi's misconception-based feedback.

## 5. Mastery learning, knowledge tracing, spacing, interleaving: what matters for a first version

### Takeaway
Tracking skills and requiring repeated success is a cheap, sensible default, but the evidence that mastery itself drives Cognitive Tutor's effect is weaker than assumed. Interleaved and spaced review have some of the best classroom evidence. BKT parameter fitting needs data a new tutor lacks, so a simple rule such as a number of consecutive correct first attempts is enough for version 1.

### Cited Findings

**Mastery in practice**
- In the RAND trial logs (18 high schools, 4,460 students, descriptive) about 85% of worked sections in year 1 and 81% in year 2 ended in mastery. Other sections ended by exhausting problems ("promotion"), reassignment, or stopping — [Israni et al. 2018](https://arxiv.org/pdf/1802.08616).
- Students progressed without mastery and worked units out of order more often in year 2, the year with the larger effect — [same](https://arxiv.org/pdf/1802.08616).
- Mastery rates: Bridge to Algebra 92%, Algebra I 83%, advanced 75% — [same](https://arxiv.org/pdf/1802.08616).
- Sales & Pane 2017: students more likely to master sections may gain less, casting doubt on mastery as the mechanism. Students attempting more sections had larger effects, and those with high or low assistance had smaller ones — [as summarised in same](https://arxiv.org/pdf/1802.08616).
- Yet teacher reassignment before mastery was associated with lower posttests, estimate -0.15 ± 0.14 with sensitivity bounds, varying by classroom (SD 0.18) — [same](https://arxiv.org/pdf/1802.08616) [OBS].
- Bloom-style mastery claims: Bloom's two sigma combined tutoring with mastery; the tutoring-only estimate is about 0.79 — [Ma et al. 2014](https://www.cs.uky.edu/~sgware/reading/papers/ma2014intelligent.pdf). An older claim that was later weakened.

**Knowledge tracing**
- Khajah, Lindsey & Mozer 2016: BKT with known extensions matched DKT; knowledge tracing may not need depth, and shallow models offer greater interpretability — [arXiv](https://arxiv.org/abs/1604.02416v2). Predictive accuracy, not learning outcome.
- Pelánek 2017: the literature gives no clear guidance on choosing a model; BKT and logistic models serve different purposes — [UMUAI](https://springerlink.bibliotecabuap.elogim.com/content/pdf/10.1007/s11257-017-9193-2.pdf).
- Koedinger et al. 2023 (PNAS) [OBS]: 1.3 million observations, 27 datasets. Students differ in starting point, but learning rate is similar, about 0.1 log odds or 2.5% accuracy per opportunity — [abstract](https://pesquisa.bvsalud.org/ses/resource/pt/mdl-36940328). Replicated on MATHia by Carnegie Learning staff [VENDOR] — [EDM 2024](https://educationaldatamining.org/EDM2024/proceedings/2024.EDM-short-papers.40/index.html). Challenged in 2026: capping at ten opportunities raises the median learning-rate IQR by 75% — [arXiv 2605.01690](https://arxiv.org/pdf/2605.01690) [PREPRINT].

**Interleaving and spacing**
- Rohrer, Dedrick, Hartwig & Cheung 2020 [RCT-field, pre-registered, cluster]: 54 grade 7 classes, four months. On an unannounced test a month later, interleaved 61% vs blocked 38%, d = 0.83 — [paper](https://Www.Gwern.net/doc/psychology/spaced-repetition/2019-rohrer.pdf). One district; not a first introduction to a method — [briefing](https://www.structural-learning.com/research-briefings/mix-it-up). Blocked practice was 78% of textbook problems — [same paper](https://zenodo.org/record/4676278/files/HartwigRohrerB.pdf?download=1).
- An IES-funded replication is planned at about 189 classrooms and 3,780 students; I found no results — [IES](https://ies.ed.gov/use-work/awards/systematic-replication-study-interleaved-mathematics-practice). Expect shrinkage, as in Section 1.
- Spacing: Murray et al. 2025 [META] g = 0.28 over 27 studies; retrieval practice for maths inconclusive — search-surfaced review, [Educational Psychology Review record](https://link.springer.com/article/10.1007/s10648-022-09677-2) (exact source not verified). Lyle et al. 2020: spaced quiz performance was worse short-term, but retention was better into the next semester, so short-term metrics can mislead — [same review](https://link.springer.com/content/pdf/10.1007/s10648-022-09677-2.pdf).

### Inferences
Priority order for version 1:

| Priority | Feature | Why |
|---|---|---|
| Must | Skill tags on each step, and logging of attempts and hints | Everything later depends on this, and it is cheap in a rule-based engine |
| Must | Simple mastery rule, for example 3 correct first attempts in a row, with a cap | Avoids endless loops; a cap mirrors "promotion" |
| Should | Mixed review of earlier skills | Strong classroom evidence and a simple scheduler |
| Could | Spaced resurfacing by days since last practice | Modest effect, needs multi-day use |
| Later | Fitted BKT or logistic model | Needs logs from real students; defaults can be borrowed meanwhile |
| Not needed | Deep knowledge tracing | No learning evidence, poor explainability |

- Learners who need more practice should get it: the learning-rate finding supports opportunity count as the key driver, even if the size of the regularity is disputed.
- Report persistence, not a mastery percentage. Short-term tutor correctness can mislead, as spacing shows.

### Gaps
- No RCT found isolates adaptive mastery selection vs fixed sequence in school algebra at scale.
- No adaptive-spacing tutor trial for algebra was found. Results of the Rohrer replication are unknown.
- The Murray 2025 citation and its exact URL need confirmation. The figure came through a search summary.
- Default BKT parameters and the "95% mastery" threshold source were not checked.

## 6. Grade range, topics, and the best misconception lists

### Takeaway
Target Algebra I content for grades 7-9, with linear equations as the core, and carry fraction and integer prerequisites into it. Evidence is strongest here: the main RCTs are grades 7-9. The most actionable error sources are the mal-rule tradition, Booth's Algebra I analyses, Knuth/Alibali on the equal sign, and Eedi's taxonomy.

### Cited Findings

**Grade range**
- Largest trials: Cognitive Tutor Algebra I in grades 8-12 with 8th grade middle school arm — [WWC 82101](https://ies.ed.gov/ncee/WWC/Study/82101); ASSISTments in grade 7 — [WWC](https://ies.ed.gov/ncee/wwc/Study/86375); interleaving in grade 7 — [Rohrer](https://Www.Gwern.net/doc/psychology/spaced-repetition/2019-rohrer.pdf).
- In the strict 2025 review, elementary g = 0.266, middle g = 0.256, and only two high school studies — [Leite et al. 2025](https://arxiv.org/abs/2511.04997).
- College: Steenbergen-Hu & Cooper 2014 g = .35, across subjects — [Ma et al. 2014](https://www.cs.uky.edu/~sgware/reading/papers/ma2014intelligent.pdf). Negative-sign errors persist in College Algebra through Calculus II (Cangelosi et al.) — [secondary, core.ac.uk](https://core.ac.uk/download/323891622.pdf).

**Topics and documented errors**
- Linear equations: Payne & Squibb 1990 classified mal-rules in one-unknown linear equations from secondary school tests — [Cognitive Science record](https://api.crossref.org/works/10.1207%2FS15516709COG1403_4). Sleeman's mal-rules include moving a number across the equals sign and failing to change the sign, called "manipulative" errors where students know the rule but misapply it — [secondary](https://core.ac.uk/download/323891622.pdf).
- Equal sign: Knuth et al. 2006, 177 middle schoolers. Understanding of the equal sign was related to equation-solving even controlling for maths ability, cross-sectional — [JRME](https://www.nctm.org/Publications/journal-for-research-in-mathematics-education/2006/Vol37/Issue4/Does-Understanding-the-Equal-Sign-Matter_-Evidence-from-Solving-Equations/). Alibali et al. 2007: operational views in grade 6 tracked ability to solve equivalent equations by grade 8 — [search-surfaced citing paper](https://par.nsf.gov/servlets/purl/10092189) (URL attribution unverified).
- Persistent errors: Booth et al. 2014 analysed which Algebra I errors are most persistent and which predict standardized-test difficulty. Error prevalence varied by content and time of year, and some errors at certain levels signalled later difficulty — [abstract](https://docs.lib.purdue.edu/jps/vol7/iss1/3). Prior work links equal-sign and negative-sign misconceptions to equation-solving trouble — [paper record](https://core.ac.uk/download/77937877.pdf).
- Prerequisites: Welder 2012 reviews brackets, equality, operational symbols, and letter use — [record](https://scite.ai/authors/rachael-m-welder-dKMz6j). Bush & Karp 2013 is a review of prerequisite algebra skills and misconceptions in the middle grades, Journal of Mathematical Behavior 32 — [citing dissertation](https://ir.library.louisville.edu/etd/187). Conceptual and procedural knowledge of equation solving build each other (Schneider, Rittle-Johnson & Star 2011) — [paper](https://www.uni-trier.de/fileadmin/fb1/prof/PSY/PAE/Forschung/SchneiderEtAl2011.pdf).
- Empirical lists at scale: Gurung et al. 2023 found common wrong answers stable over 5 years in grades 6-8 Illustrative Math and EngageNY — [paper](https://par.nsf.gov/servlets/purl/10417271). Eedi's Kaggle competition linked distractors in maths multiple-choice questions to a misconception taxonomy — [Eedi](https://www.eedi.com/news/from-wrong-answers-to-real-insights-how-we-used-a-kaggle-challenge-to-map-student-misconceptions). Dataset size and licence need checking.

### Inferences
Suggested scope for a first version, ordered from strongest to weaker justification:

1. One-step and two-step linear equations, then variables on both sides. Dominant in the literature, and each step is checkable by a rule engine.
2. Distribution, combining like terms, and bracket removal.
3. Equations with fractions, once fraction operations are included.
4. Exponent rules as a later unit. This one rests on general textbook-style knowledge here, since I found no dedicated strong source.

A starting bug list, all of which need validation on real student logs:

| Family | Example | Source strength in these notes |
|---|---|---|
| Transposition without sign change | 2x + 3 = 7 → 2x = 7 + 3 | Sleeman mal-rule |
| Negative-sign handling | -(x - 3) → -x - 3 | Booth, Cangelosi |
| Equal sign as "gives answer" | 3 + 4 = 7 + 2 = 9 | Knuth, Alibali |
| Letter and bracket misuse | 2(x + 3) → 2x + 3 | Welder (examples mine) |
| Conjoining unlike terms | 2x + 3 → 5x | Examples mine, needs a source |
| Exponent errors | (x + y)² → x² + y² | Examples mine, needs a source |

- Common wrong answers are stable, so a tutor could learn its own top-3 list per problem from logs, an alternative to authoring every bug up front.

### Gaps
- I could not obtain Booth 2014's error ranking, or Bush & Karp's and Welder's full lists, or Payne & Squibb's frequencies. A search snippet says mal-rule frequency is highly skewed and rules are unstable, but I could not trace the citing source, so it is unconfirmed.
- Specific error examples in the table are illustrative, written by me. Only the families are sourced, and some not at all.
- No frequency data for exponent or distribution errors was found from an authoritative source. Kieran, Matz, and Koedinger & Nathan were not retrieved.
- The Eedi taxonomy size and the NeurIPS 2020 diagnostic-questions dataset details were not confirmed.
