# Data, Evaluation Methods and Competing Tools for a Symbolic Algebra Tutor

Status: current to 31 October 2026. Not legal advice. Evidence labels used below: **[Primary]** read in the original paper, statute, regulator page or licence file; **[Secondary]** taken from a third party or a search summary only; **[Vendor]** the seller's own claim. Kaggle pages, DataShop dataset pages and most eCFR pages could not be read by the research tools, so anything that depends on them is flagged.

## What public datasets contain actual student algebra steps or wrong answers?

### Takeaway
Real typed algebra steps with error information exist almost only in PSLC DataShop, which is free for research but bans commercial use and redistribution. The most directly useful small test set is CogTutorBugs (about 5,700 bug steps from 95 students). The Eedi sets are larger but hold multiple-choice answers rather than steps, and every strong dataset found is non-commercial or has terms that could not be verified.

### Cited Findings

Summary table (details and sources in the bullets that follow).

| Dataset | Real students? | Step-level? | Size | Licence or terms | Redistribution |
|---|---|---|---|---|---|
| DataShop, general | Yes | Yes (tutor transactions) | Varies | Research only, not commercial | Prohibited |
| Cog Tutor 2010 Equation Solving / CogTutorBugs | Yes | Yes | 130,823 interactions, 95 students, 5,744 bug steps | DataShop terms on source; repo licence not read | Check; DataShop bans it |
| KDD Cup 2010 (Cognitive Tutor) | Yes | Yes | 8.9M and 20.0M steps; dev set 3.69M | Terms not found | Unverified |
| APTA #5549, #5604 and Lynnette-based sets | Yes | Yes | >10,000 steps, 164 students (APTA) | DataShop terms; project access may need PI approval | Prohibited |
| Eedi NeurIPS 2020 | Yes | No (MCQ answer) | >20M answers | CC BY-NC-ND 4.0 | Unmodified, non-commercial only |
| Eedi Kaggle 2024 (Mining Misconceptions) | Yes, label origin unverified | No (question + distractor) | About 1.8k real training examples per winner | Not verified | Unverified |
| MIME / MAP Kaggle 2025 | 73% real, 27% synthetic | No (MCQ + written explanation) | 38,095 real + 14,368 synthetic, 15 items | README says CC BY-NC 4.0 (wording is inconsistent) | Non-commercial with attribution, likely |
| ASSISTments public sets | Yes | Partial, per problem | Varies | No commercial use; deletion duty on identifiers | Not clearly stated |
| MathE | Yes (university) | No | 9,546 answers, 372 students, 833 questions | CC BY 4.0 | Yes, with attribution |
| Khan Academy | No public response data found | n/a | n/a | CoMTA: evaluation-only licence | No |
| MATHia | No public set found | n/a | n/a | Customer or partner route | No |
| MathDial | Simulated students | Dialogue | About 3k dialogues (arXiv says 1.5k) | CC BY 4.0 | Yes |
| MalruleLib | Synthetic | Yes (generated traces) | 101 malrules, 498 templates | Paper CC BY 4.0; repo licence not checked | Check repo |

PSLC DataShop
- [Primary] The terms say data is for research, not commercial, purposes; "You will not distribute data obtained from DataShop"; and no attempts may be made to de-anonymize. Collaborators need their own accounts. The terms page does not mention IRB or citation — [DataShop Terms](https://pslcdatashop.web.cmu.edu//Terms)
- [Secondary] Access is free, open datasets can be viewed directly, and private ones need a request to the project PI via "Request Access" — [DataShop mirror FAQ / Terms](https://datashop.phzh.ch/help?page=terms); [DataShop FAQ mirror](https://datashop.phzh.ch/about/faq.html)
- [Primary] Cognitive Tutor Algebra I logs: 130,823 interactions, 9,590 responses, 95 students, 5,744 BUG steps. A baseline 24-label scheme covers 3,318 steps and a new 19-label scheme covers 5,339 steps — [Algebra Error Classification with LLMs](https://ar5iv.labs.arxiv.org/html/2305.06163)
- [Primary] The labelled set is public on GitHub, built from DataShop's "Cog Tutor 2010 Equation Solving (sch_bd1124)". The tutor's BUG outcomes were filtered and the feedback messages grouped into 19 categories. The repo has a LICENSE file whose text could not be read — [CogTutorBugs](https://github.com/umass-ml4ed/CogTutorBugs)
- [Secondary] KDD Cup 2010 competition sets: Algebra 2008-09 has 8,918,055 steps and Bridge to Algebra 2008-09 has 20,012,499 steps — [NTU slides](https://www.csie.ntu.edu.tw/~cjlin/courses/dmcase2010/slide_long.pdf). A development subset (Bridge to Algebra 2006-07) has 3,686,871 interactions, 1,146 students and 19,258 questions — [Knowledge Tracing survey](https://arxiv.org/pdf/2201.06953). Hosted at pslcdatashop.web.cmu.edu/KDDCup per the [EduData documentation](https://edudata.readthedocs.io/en/latest/build/blitz/KDD%20Cup%202010.html)
- [Secondary] Datasets #5549 and #5604 come from IRB-approved middle-school studies with the APTA equation tutor, with over 10,000 step interactions and 164 students in grades 6-8 — [Optimizing Mastery Learning](https://arxiv.org/pdf/2506.17577); [Response-Time Propensities](https://arxiv.org/pdf/2605.08943)
- [Secondary] Lynnette is a step-based linear-equation tutor, and at least one DataShop study, Equation Collaboration Study II (ID 5153), used a tutor based on open-source Lynnette — [Simulating Learners](https://arxiv.org/pdf/2605.21613); [CTAT+TutorShop](https://arxiv.org/pdf/2502.10395)

Eedi
- [Primary] NeurIPS 2020: over 20 million answers, September 2018 to May 2020, four-option multiple choice, students aged about 7-18 — [Challenge paper](https://arxiv.org/abs/2007.12061v2); [results paper](https://arxiv.org/pdf/2104.04034)
- [Secondary] Licence is CC BY-NC-ND 4.0 per Eedi's project page, so non-commercial and no modified redistribution — [Eedi project page](https://eedi.com/projects/neurips-education-challenge)
- [Vendor] Eedi 2024 Kaggle competition: Eedi had many responses but no labels linking wrong answers to misconceptions, and calls manual tagging "Painful. Slow. Inconsistent. Not scalable." The winner's first stage used 10k synthetic and 1.8k real examples — [Eedi blog](https://www.eedi.com/news/from-wrong-answers-to-real-insights-how-we-used-a-kaggle-challenge-to-map-student-misconceptions)
- [Primary] MIME (the data behind the MAP Kaggle competition): 52,463 explanations, of which 38,095 are originals and 14,368 are synthetic paraphrases, over 15 questions in grades 4-8, covering rational numbers and equations and functions. Competitors' training file held question text, chosen answer, explanation, category and misunderstanding — [Crossley et al. 2026](https://aclanthology.org/2026.aimecon-main.33.pdf)
- [Primary] 24% of explanations were double-coded, with Cohen's kappa .70-.90; one item was dropped for weak reliability; student ID numbers are included — [Rittle-Johnson et al. 2025](https://aclanthology.org/2025.aimecon-wip.3.pdf)
- [Primary] MIME is on GitHub, minus about 700 held-out test samples. The README's sentence reads "Creative Commons Attribution 4.0 International License (CC BY-NC 4.0)", which conflicts with itself; treat it as non-commercial until the authors confirm — [MIME repo](https://github.com/scrosseye/mime_dataset)
- [Secondary, weak] One Hugging Face thread says data on Kaggle was marked MIT, but that thread's dataset may not be the MAP competition and the claim is user-reported — [HF discussion](https://huggingface.co/datasets/kaggle-map/data/discussions/2). A search summary also linked MIME to CC-BY 4.0 at analyse.kmi.open.ac.uk; that site looks like a different dataset, so the claim is discarded here — [EDM prize page](https://educationaldatamining.org/data-set-awards/)

ASSISTments
- [Primary, secondary mix] The official 2009-10 skill-builder page asks users to cite the page and warns of duplicated records in earlier copies — [ASSISTments data](https://sites.google.com/site/assistmentsdata/home/2009-2010-assistment-data). Mirrors exist on IEEE DataPort with no licence shown — [DataPort](https://ieee-dataport.org/documents/assistments-2009-2010)
- [Secondary] Terms: agree not to commercialize, and delete and report anything that identifies a student — [ASSISTments terms](https://sites.google.com/site/assistmentsdata/termsofuseforusingdata). The test-bed terms require acknowledgement in publications and making data and algorithms public in papers — [Test bed terms](https://sites.google.com/site/assistmentstestbed/4-analyze-data/terms-of-use-for-data). E-TRIALS requires an IRB exemption from a university or institution to access anonymized data — [E-TRIALS](https://etrialstestbed.org/run-a-study/Disseminate)
- [Primary] MalruleLib's authors state that ASSISTments logs interactions at scale but "does not capture actual student solutions" — [MalruleLib](https://arxiv.org/pdf/2601.03217)

Khan Academy and MATHia
- [Secondary] No public student-response dataset found; forum requests for one went unanswered and the public API is shut down — [Khan support forum](https://support.khanacademy.org/hc/en-us/community/posts/360036186612-Downloading-SAT-Rdg-Wrtg-practice-results-time-correct-answers-for-class)
- [Primary] CoMTA, Khan's tutoring accuracy benchmark, is under the Khan Academy Evaluation Dataset License: evaluation of AI models only, no redistribution, no training, no production use. Commercial use of insights from permitted evaluation is allowed. The repo page does not say whether the data is from real students — [Khan repo](https://github.com/Khan/tutoring-accuracy-dataset)
- [Primary] Oreopoulos and Low obtained Khan platform data through a data-sharing agreement, which shows the route is partnership rather than download — [EdWorkingPaper 26-1551](https://edworkingpapers.com/ai26-1551)
- [Secondary] No public MATHia dataset found; reporting is customer-facing — [Carnegie help](https://support.carnegielearning.com/help-center/math/article/where-is-my-mathia-data/). The KDD Cup Cognitive Tutor data above is the closest public relative

MathE and others
- [Primary] MathE: 9,546 answers to 833 questions from 372 students in 8 countries, February 2019 to December 2023, higher-education topics, CSV, CC BY 4.0 — [Zenodo record](https://zenodo.org/record/10964772); [Data in Brief](https://pmc.ncbi.nlm.nih.gov/articles/PMC10912334)
- [Secondary] MathDial: teachers tutoring an LLM playing the student, about 3k dialogues, CC BY 4.0. The student errors are simulated, so it cannot validate real error diagnosis — [HF card](https://huggingface.co/datasets/eth-nlped/mathdial/blob/refs%2Fpr%2F2/README.md); [paper](https://arxiv.org/pdf/2305.14536)
- [Primary] MalruleLib: 101 executable malrules drawn from 67 sources, 498 templates, over one million generated instances, and a mapping of malrules to academic sources. It is synthetic — [MalruleLib](https://arxiv.org/pdf/2601.03217)
- [Secondary] MalAlgoQA: about 807 questions annotated with misconceptions — cited in [MalruleLib](https://arxiv.org/pdf/2601.03217)
- [Secondary] Math Misconceptions Benchmark: 55 algebra misconceptions, 220 examples, educator-validated — [arXiv 2412.03765](https://arxiv.org/pdf/2412.03765)
- [Secondary] ErrorRadar claims 2,500 multimodal questions from real student responses, with error-step and category tasks — [ErrorRadar](https://arxiv.org/html/2410.04509v3)

### Inferences
- Best test order for an algebra engine: (1) CogTutorBugs for typed equation-solving steps; (2) DataShop raw exports for coverage at scale; (3) the Eedi 2024 set for "can a rule reproduce this distractor and its labelled misconception"; (4) MIME for its algebra items only; (5) MathE as a freely shareable public demo set, though it is university-level.
- CogTutorBugs labels come from the tutor's own feedback messages. A classifier scoring 85% is reproducing the tutor's rule output, not human judgment, so it should be treated as a silver standard.
- All major sets are non-commercial or unclear. A hobby evaluation fits; a later paid product should not ship models or rule weights tuned on them without checking terms. Publish scores and code, not data. A small self-collected or synthetic fixture set is needed for the public repository.
- MalruleLib is a useful rule source and a regression suite. It must not be reported as student-data validation, because every trace comes from the rules themselves, so a matching engine would score near perfectly by construction.

### Gaps
- Could not open Kaggle pages. Data rules and licences for both Eedi competitions are unverified, and Kaggle competition rules often limit use. Check by hand while logged in.
- Could not open individual DataShop dataset pages. Whether the Lynnette and Cog Tutor sets are public or need PI approval, and exact Lynnette IDs and error counts, are unknown.
- From memory only, not confirmed: the KDD Cup files carry step names but not the student's typed input, while full DataShop transaction exports do have Input and feedback fields. Verify before planning around it.
- EDM Cup 2023 data contents and licence were not found. Whether ASSISTments exports hold usable wrong-answer text is unverified.
- Whether the NeurIPS release includes question text or only images was not confirmed.
- ErrorRadar's licence and CoMTA's contents were not checked.
- No public dataset of handwritten or typed multi-line algebra work by US K-12 students, with human-coded bugs and a permissive licence, was found.

## How should bug diagnosis be measured?

### Takeaway
No standard metric suite or accepted coverage baseline for algebra bug diagnosis was found. The honest approach is to report detection, coverage, precision, false-diagnosis rate and next-error prediction separately, on data held back from rule authoring, with human agreement as the ceiling. Published human agreement is only about kappa 0.63-0.90.

### Cited Findings
- [Secondary] Sleeman's work claimed algebra errors could be largely explained by manipulative mal-rules — [ERIC ED258847](https://files.eric.ed.gov/fulltext/ED258847.pdf)
- [Secondary] Payne and Squibb (1990) studied elementary algebra errors in three schools using mal-rules, and their abstract says algebra performance can remain highly unsystematic at later stages of learning. No reliable coverage figure could be extracted; the full text was blocked — [PhilPapers record](https://philpapers.org/rec/PAYAMA); [Cognitive Science](https://onlinelibrary.wiley.com/doi/pdfdirect/10.1207/s15516709cog1403_4)
- [Primary] Classification baseline on real algebra errors: BERT 80.68±1.1% on 24 labels; on the 19-label scheme 82.02±1.09% from the equation alone and 85.90±1.86% with action information. No rule-based accuracy is reported, so no direct rule comparison exists there — [Algebra Error Classification](https://ar5iv.labs.arxiv.org/html/2305.06163)
- [Primary] First-error-step localization, random baselines 18.32% (VtG) and 9.52% (PRM800K). Best results about 64-65% on VtG and about 51% on PRM800K with a gold or corrected solution; GPT-4o without a solution scored about 54% and 39% (table row order inferred from the text) — [Srivatsa et al., EMNLP 2025](https://arxiv.org/pdf/2509.01395)
- [Primary] Predicting a student's next answer from one worked error (Malrule Reasoning Accuracy): 66% direct solving falls to 40% cross-template across nine models. On three large models 68.5% falls to 49.3%. Student step traces add 3-15% — [MalruleLib](https://arxiv.org/pdf/2601.03217)
- [Primary] Kaggle MAP on MIME: top MAP@3 slightly above 0.948 against a 0.80 benchmark, with the top 1,000 models at 0.94 or better. This covers 15 known items seen in training, so it is not a test on new problems — [Crossley et al. 2026](https://aclanthology.org/2026.aimecon-main.33.pdf)
- [Secondary] Eedi Kaggle 2024 used MAP@25. A silver solution reports private 0.50 — [silver solution](https://github.com/DaoyuanLi2816/Kaggle-Eedi-Mining-Misconceptions-in-Mathematics-Silver-Medal). A search summary also reported 13th place at private 0.561, but the exact page was not identified, so that figure is unconfirmed
- [Primary] Human agreement: Cohen's kappa .70-.90 per item on MIME, double-coding 24% of data — [Rittle-Johnson et al.](https://aclanthology.org/2025.aimecon-wip.3.pdf)
- [Secondary] Three maths-education experts reached Fleiss kappa 0.6799 and 0.6328 on the concepts behind student errors — [ConceptKT](https://arxiv.org/pdf/2603.24073)
- [Secondary] Kappa can be misleadingly low when raters mostly agree but categories are skewed; alternatives exist — [Gwet](https://www.agreestat.com/papers/kappa_statistic_is_not_satisfactory.pdf)
- [Primary] Scoring choice alone can dominate. On identical dialogues, strict exact match gave 42.1% remediation success and a calibrated LLM judge gave 81.3%. Detection scores were also inflated by class priors, and strong detection did not imply accurate diagnosis — [MisconceptDialogue](https://arxiv.org/html/2610.31679)

### Inferences
Proposed metric set (my recommendation, not an existing standard):
1. **Verification accuracy.** Is the step equivalent to the last one? Should be near 100% for a CAS. Report on parseable steps, and report parse-failure rate separately.
2. **Coverage.** Wrong steps with a matched rule divided by all wrong steps. Always give the denominator, and split out unparsed steps and steps left unexplained.
3. **Precision against human labels.** On a random sample of covered steps. Report with Wilson intervals and a precision-at-coverage curve, since the engine may abstain.
4. **False diagnosis rate.** Two null tests that need no human labels: (a) run on correct but unusual steps; (b) chance-fit: pair a student's wrong answer with a different problem, or inject random perturbations, and count how often some rule still "explains" it. Rule libraries can overfit silently, and this is the check that catches it.
5. **Predictive validity.** The strongest measure: does the diagnosed bug predict the same student's next wrong answer on a different template? Compare to a majority-bug baseline. MalruleLib's MRA is the closest published form, though its numbers are synthetic and should not be compared directly.
6. **Agreement ceiling.** Two raters, blind to engine output, on the same sample, reporting kappa and raw agreement. An engine cannot be credibly claimed to exceed humans where humans do not agree.

Honesty rules:
- Freeze the rule library before touching a held-out split, and split by student and by problem template, so the tuning set cannot leak in.
- Include a slip or "no systematic bug" category, since one wrong step is weak evidence of a persistent bug, as Payne and Squibb's unsystematic-performance point suggests.
- Report per-rule counts, because a few common rules can carry the score.
- Sample sizes (my calculation, 95% normal approximation): 100 labelled steps give ±10 points at 50%; 200 give ±7; 400 give ±5. Zero false diagnoses in 300 clean cases gives an upper bound of about 1% (rule of three).

### Gaps
- No published coverage percentage for an algebra malrule engine on real data was verified. No published false-diagnosis rate was found. This absence may reflect search limits, and the classic papers (Sleeman 1984, Payne and Squibb 1990) need reading in full.
- The winning score of the 2024 Eedi competition was not found; check the Kaggle leaderboard, which also settles the unconfirmed 0.561 figure.
- No agreement study specific to step-level algebra bug coding was found.

## What do the best studies say about LLM tutors and algebra, and where do LLMs beat or lose to rule-based systems?

### Takeaway
Guardrailed LLM tutors can avoid harm and may help when strongly scaffolded, but the largest school trial of Khanmigo found effects no bigger than practice software alone. LLMs lose on verified step correctness and error localisation, and win on free-text understanding, authoring speed and conversation. No head-to-head learning trial of a rule-based tutor against an LLM tutor was found.

### Cited Findings

Learning studies
- [Primary, preprint version] Bastani et al.: nearly 1,000 Turkish high-school students; practice performance up 48% with GPT Base and 127% with GPT Tutor; later unassisted exam down 17% for GPT Base, largely mitigated for GPT Tutor. GPT Base gave a correct answer only 51% of the time on the practice problems. GPT Tutor received the correct answer in its prompt plus teacher input on common mistakes — [paper PDF](https://nmdprojects.net/teaching_resources/bastani_generative_ai_can_harm_learning.pdf); published in PNAS 122(26) — [record](https://ideas.repec.org/a/nas/journl/v122y2025pe2422633122.html)
- [Primary] Kestin et al., Scientific Reports 2025: 194 eligible Harvard physics students, crossover RCT. Effect 0.63 by linear regression, 0.73-1.3 SD by quantile regression; median 49 minutes. Authors warn it is one course, depended on pre-written step-by-step answers and expert prompts, and do not recommend replacing class time. It is physics, not algebra — [PMC full text](https://pmc.ncbi.nlm.nih.gov/articles/PMC12179260/)
- [Primary] Oreopoulos and Low (August 2026, working paper, not peer reviewed): two-year cluster RCT in 18 Tennessee middle schools, remedial maths, Khanmigo in coach mode. Pooled ITT 1.26 national percentile ranks per term (SE 0.60), equal to 0.040 population SD per term and about 0.06-0.08 SD per year; implied full-year participation effect 0.14 SD. Wild cluster bootstrap p = 0.051. Licence about $15 per student per year. Authors: gains "resemble those from Khan Academy practice without AI assistance". The median student messaged on a third of practice days and in 17% of sessions containing a mistake; 14.5% of messages held a maths question or a reasoning step. State test results are still pending. Khan Academy helped with the partnership and data — [EdWorkingPaper 26-1551](https://edworkingpapers.com/ai26-1551)
- [Vendor, secondary] Sal Khan reads the same trial as gains of about 0.06-0.14 SD. One review article describes the AI layer as adding no measurable benefit; the paper's own wording is more careful and says some tutor contribution cannot be ruled out — [write-up](https://www.winssolutions.org/khanmigo-ai-tutoring-two-year-trial/)
- [Secondary] Tutor CoPilot: students of tutors with LLM guidance were 4 percentage points more likely to master topics (66% vs 62%), 9 points for lower-rated tutors, about $20 per tutor per year. Reported samples differ: 900 tutors and 1,800 students vs 783 tutors and 1,013 students. Human tutors stay in the loop — [EdWorkingPapers](https://edworkingpapers.com/ai24-1054); [J-PAL](https://www.povertyactionlab.org/print/pdf/node/8137812)
- [Secondary, with Vendor press] Eedi and Google DeepMind exploratory RCT: N=165 UK students; human tutors reviewed every LearnLM message; "at least as well as" human tutors on each outcome, and 66.2% vs 60.7% on novel-problem transfer. Sources differ on the unedited approval rate, 76.4% vs 82.3%. The press word "outperforms" goes beyond the paper — [arXiv](https://arxiv.org/abs/2512.23633v1); [Eedi news](https://www.eedi.com/news/new-exploratory-research-from-eedi-and-google-deepmind-reveals-human-in-the-loop-ai-tutoring-outperforms-human-only-support)
- [Secondary] Algebra hints: an initial study of 77 favoured human hints — [arXiv 2302.06871](https://arxiv.org/pdf/2302.06871). A later study of 274 online learners found ChatGPT help gave significant gains, with no significant difference from human-tutor help — [PLOS ONE](https://journals.plos.org/plosone/article?id=10.1371%2Fjournal.pone.0304013)
- [Secondary] Cognitive Tutor Algebra I, the rule-based benchmark: seven-state RAND cluster RCT, about 0.2 SD in the second year in high schools, not in the first year, and not significant in middle school — [Mastery Learning in Practice](https://arxiv.org/pdf/1802.08616); [IES award](https://ies.ed.gov/use-work/awards/effectiveness-cognitive-tutor-algebra-one-implemented-scale). Applying this to MATHia is an extrapolation, partly a vendor one — [Carnegie ESSA report](https://www.carnegielearning.com/hubfs/PDFs/Marketing%20Collateral%20PDFs/2023-ESSA-Math-Research-Report.pdf?hsLang=en)

Accuracy benchmarks
- [Primary] Five models on 110 college-algebra problems from intelligent tutors: 85.5% overall, GPT-4o best at 97.3%, compared with 100% for the traditional tutors. In 150 tutoring dialogues, only 56.6% were entirely correct, GPT-4o about 75%. Errors included rejecting correct student answers — [Beyond Final Answers](https://arxiv.org/html/2503.16460)
- [Primary] Borchers and Shou: on 75 real ITS scenarios, even the best model only marginally mimicked ITS adaptivity; GPT-4o gave overly direct feedback. The authors judge current LLM tutoring unlikely to rival effective ITS. This is a prompt-variation benchmark, not a learning trial — [arXiv 2504.05570](https://arxiv.org/pdf/2504.05570)
- [Primary] Small open-weight models (7B-14B) on 55-way misconception diagnosis: best Acc@1 0.545 (Qwen3.5-9B). Supplying pipeline information showed no detectable benefit (p = 0.263), and tutors showed little sensitivity to a deliberately wrong diagnosis. All based on simulated students — [MisconceptDialogue, October 2026](https://arxiv.org/html/2610.31679)
- [Secondary] GPT-4-turbo reached up to 83.9% on the same benchmark when constrained by topic — [arXiv 2412.03765](https://arxiv.org/pdf/2412.03765)
- [Primary] Cross-template next-error prediction: LLMs at 40% on average, solving ability does not transfer — [MalruleLib](https://arxiv.org/pdf/2601.03217)
- [Primary] First-error localisation peaks around 64-65%; the authors find problem-solving ability has little bearing — [Srivatsa et al.](https://arxiv.org/pdf/2509.01395)
- [Primary] MathDial authors note that strong problem-solving LLMs can still generate factually incorrect tutoring content, and fine-tuned small models can beat prompted large ones — [MathDial](https://arxiv.org/pdf/2305.14536)
- [Secondary, title only, paper not read] Vision models underperform with struggling students and misdiagnose errors — [Aftermath of DrawEduMath](https://arxiv.org/pdf/2603.00925)

### Inferences
| Task | Likely stronger | Basis |
|---|---|---|
| Is this step mathematically valid? | Rule/CAS | 100% vs 85.5% on problems; CAS checking is deterministic for supported forms |
| Locating the first wrong step | Rule/CAS | LLM about 64% at best; a CAS can check equivalence line by line |
| Naming a known bug in supported forms | Rule, if covered | Reproducible and auditable; LLM 40-55% in closed tests. No head-to-head on the same real data |
| Errors outside the rule library, odd notation | LLM | Rule engine can only abstain |
| Student free-text explanations | LLM | MAP@3 0.948, on seen items |
| Natural dialogue, hint wording, authoring cost | LLM | PLOS ONE hint results; Tutor CoPilot; [MalruleLib](https://arxiv.org/pdf/2601.03217) notes ITS need substantial hand engineering |
| Delivering learning | Unsettled | About 0.2 SD for CTAI (year 2) vs about 0.06-0.14 SD for Khanmigo, but different populations and outcomes, so not comparable |

- The positive LLM results depend on grounding: GPT Tutor received the correct answer, Kestin's tutor relied on pre-written solutions, Tutor CoPilot and LearnLM kept humans in the loop. A CAS can supply that grounding automatically, so a hybrid (engine checks, LLM words the message) is the natural design. MisconceptDialogue warns that an LLM may ignore a supplied diagnosis, so the hybrid must be tested, not assumed. That finding concerns small models and simulated students.
- The Tennessee engagement result applies equally to a symbolic tutor: diagnosis is worthless if students will not enter steps. Step entry may be the real barrier, and an honest evaluation should measure it.
- The Bastani result favours a tool that does not give final answers by default.
- Most accuracy benchmarks test 2024-25 models. Frontier models in late 2026 are likely better at checking, so old numbers should not be cited as current limits.

### Gaps
- No direct RCT or same-data comparison of a rule-based tutor against an LLM tutor was found.
- No 2026 benchmark of current frontier models on real student algebra steps was found.
- VtG's "student" solutions may derive from simulated data, which was not confirmed; PRM800K is not student work.
- The J-PAL/University of Toronto Khanmigo trial in Canada mentioned in secondary sources has no located results, and it may or may not overlap the Tennessee paper's authors.
- Whether the Bastani PNAS tables match the preprint percentages exactly was not checked. Statistical significance of the LearnLM transfer gap was not checked.

## What products occupy this space in 2026, what do they do poorly, and what do they cost?

### Takeaway
The market splits into answer solvers ($7-12 per month, free answers), LLM tutors (Khanmigo, MathGPT) and school-sold ITS (MATHia). No independent learning evidence was found for the consumer solvers, and pricing is noisy. An engine that diagnoses the student's own steps appears uncommon, but that was not hands-on tested.

### Cited Findings

Prices are as reported, and most could not be confirmed on vendor pages.

| Product | Owner / type | Free tier | Paid | Evidence quality |
|---|---|---|---|---|
| Photomath | Google since 2023; solver | Sources conflict: unlimited steps vs answers only | Plus $9.99/mo, $59.99 or $69.99/yr | Secondary |
| Mathway | Chegg (from memory, not sourced); solver | Answers | $9.99/mo | Secondary, official plans URL 404 |
| Symbolab | Solver | Daily limits; 2 per day in one source | $6.99/mo, $24.90/6 mo, $29.99/yr; another source $11.99/mo | Secondary, competitor blog |
| Gauth | ByteDance; AI homework helper | 3 or about 11 questions/day | $9.99 or $11.99/mo; $99.99/yr | Secondary, conflicting |
| Khanmigo | Khan Academy; LLM tutor | Teachers free | Official page: $4/mo or $44/yr; districts on request | Primary page, conflicting aggregator claims |
| MathGPT | Chat tutor (ownership unclear) | Not established | From $11.96/mo (third party); Essentials, Advanced, institutional | Secondary |
| MATHia | Carnegie Learning; ITS | None found | Sold to schools; no public price found | Not found |
| Graspable Math / Slate / Desmos | Manipulation tools | Not established | Not established | Not found |

- [Secondary] Photomath: free with camera and typed input, Plus adds tutorials and textbook solutions, billing through app stores, weaker beyond intro calculus. The source is a competing tutoring firm — [My Engineering Buddy](https://www.myengineeringbuddy.com/blog/photomath-reviews-alternatives-pricing-offerings/). Answer-only free tier and other pricing — [Toolradar](https://toolradar.com/compare/photomath-vs-symbolab)
- [Secondary] Symbolab: Pro is mainly about steps; complaints include non-refundable payments and auto-renew; 2.8/5 Trustpilot on just 5 reviews. Page updated 12 July 2026, competitor source — [My Engineering Buddy](https://www.myengineeringbuddy.com/blog/symbolab-math-solver-reviews-alternatives-pricing/)
- [Secondary] Gauth: Axios reports the privacy policy lists registration data, photos, chats, contacts and purchases, plus location access, and that ByteDance owns it behind a Singapore listing — [Axios](https://www.axios.com/2024/04/07/tiktok-bytedance-gauth-education-ai-app). Concerns about state access are critics' concerns, not established fact. Pricing conflict — [flowith](https://flowith.io/blog/10-best-gauth-alternatives-math-homework-2026); [aitoolsbakery](https://aitoolsbakery.com/blog/photomath-vs-gauth/)
- [Primary] Khanmigo official pricing: teachers free, learners and parents $4/month or $44/year — [Khanmigo pricing](https://www.khanmigo.ai/pricing). Aggregator sites instead claim learner access became free, in late 2024 or March 2026; these look unreliable but the fetched page might be stale, so verify in a browser — [aitoolsatlas](https://aitoolsatlas.ai/tools/khanmigo/pricing)
- [Secondary] Only about 15% of students with access regularly use Khanmigo, per a Khan statement as reported — [EdTech Innovation Hub](https://www.edtechinnovationhub.com/news/only-15-percent-of-students-with-access-to-khanmigo-actually-use-it-khan-academy-admits)
- [Secondary] MathGPT plans — [mathgpt.ai](https://www.mathgpt.ai/?p=60); [Toolradar](https://toolradar.com/tools/mathgpt/calculator). The MathGPT brand from GotIt in 2023 may or may not be the same product — [THE Journal](https://thejournal.com/Articles/2023/03/15/PhotoStudy-Parent-GotIt-Unveils-MathGPT-Platform-Custom-Offering-for-Math-Education-Providers.aspx?Page=2)
- [Secondary] Graspable Math is a gesture-based algebra notation tool, and sources are dated — [Alice Keeler, 2021](https://alicekeeler.com/2021/07/26/math-teachers-graspable-math-is-for-you/); [Inside Indiana Business](https://www.insideindianabusiness.com/articles/iu-startup-receives-900k-from-doe). Its current site did not render to the tools

### Inferences
- Solvers work forward from the problem to a clean solution, so their business value is giving answers. The Bastani result suggests that pattern risks a crutch effect, but no study of these specific apps was found, so this is an extrapolation.
- The likely open gap is: student types their own lines, the tool checks each line, names the likely bug, and withholds the answer. MATHia and Lynnette-style tutors do this inside fixed problem sets and school contracts. A free, open, any-problem version could differ. This needs hands-on checks before being stated as fact.
- Free and cheap anchors (Photomath free, Khanmigo at $4/mo or less) leave little room for a paid hobby product. Trust, privacy and open evaluation are more plausible advantages than price.

### Gaps
- Official prices for Photomath, Mathway, Symbolab and Gauth could not be read; the guessed URLs for Symbolab and Mathway returned 404.
- Nothing current was retrieved for Desmos, Slate or Graspable Math, including pricing. "Slate" could not be identified as a product.
- No MATHia price was found. No independent learning study for Photomath, Mathway, Symbolab, Gauth or MathGPT was found.
- "What they do poorly" rests on reviews and inference, not testing. A one-hour hands-on test with deliberately wrong steps would close this.

## What applies under COPPA, FERPA, GDPR and IRB rules, and what is the lowest-risk design?

### Takeaway
If nothing personal is collected, COPPA by the FTC's wording does not attach, and FERPA does not directly bind a hobbyist. A static, no-account, in-browser site with no analytics and no free-text fields is the lowest-risk design. The soft spots are server and CDN logs (IP addresses count as personal information), and working with schools, which brings in school policy, state law and research review.

### Cited Findings

COPPA
- [Primary] Timeline: amendments published 22 April 2025, effective 60 days later, with 365 days to comply — [Federal Register text](https://www.govinfo.gov/content/pkg/FR-2025-04-22/html/2025-05904.htm). So full compliance applied from 22 April 2026 — [Hunton](https://www.hunton.com/privacy-and-cybersecurity-law-blog/coppa-rule-amendment-compliance-deadline-approaches)
- [Primary] FTC's own summary: separate parental consent for third-party sharing, data kept only as long as needed and not indefinitely, biometric and government identifiers added to personal information, Safe Harbor transparency. Ed-tech changes were dropped — [FTC press release](https://www.ftc.gov/news-events/news/press-releases/2025/01/ftc-finalizes-changes-childrens-privacy-rule-limiting-companies-ability-monetize-kids-data)
- [Primary] Rule text: operators must keep a "written information security program" (§312.8), and a "written data retention policy" (§312.10). A new stand-alone "mixed audience" definition was added — [Federal Register text](https://www.govinfo.gov/content/pkg/FR-2025-04-22/html/2025-05904.htm). The preamble says new §312.4(d)(3) is meant to help the Commission monitor use of the internal-operations exception
- [Secondary, FR text] The proposed school-authorization exception was not finalized, to avoid conflict with possible FERPA amendments, and the FTC will keep enforcing under existing guidance — [FR via regulations.gov](https://downloads.regulations.gov/FTC-2024-0003-0281/content.htm)
- [Primary] FTC FAQ (dated July 2020, with a January 2025 penalty note, so it predates the amendments):
  - COPPA applies to commercial sites directed to under-13s that collect personal information, and only to services that collect, use or disclose it (A.2, C.1)
  - Collection includes passive tracking by persistent identifier, and information children volunteer (A.10)
  - IP addresses and cookie IDs are personal information, with an exception for support for internal operations (C.5, I.2)
  - Uploading or editing photos on a device, with no transmission, is not collection by itself (F.5)
  - General-audience services have duties only on actual knowledge of an under-13 user (A.12), and child-directed services generally may not age-screen (D.4)
  - Non-profits outside FTC Act jurisdiction are not covered, and foreign sites directed to US children are (B.5, B.7)
  - Schools can consent as the parent's agent for educational purposes only, no other commercial purpose. Schools, not individual teachers, should decide; the operator must give direct notice and remains liable (N.1-N.3, N.5)
  - All from [FTC COPPA FAQ](https://www.ftc.gov/business-guidance/resources/complying-coppa-frequently-asked-questions)

FERPA
- [Primary] FERPA covers agencies or institutions receiving Department of Education funds that provide education or direct such institutions — [34 CFR 99.1](https://www.law.cornell.edu/cfr/text/34/99.1). It gives parents access and some control over disclosure of records; rights pass to the student at 18 or on entering postsecondary study — [ED](https://studentprivacy.ed.gov/faq/what-ferpa)
- [Secondary] A vendor counts as a "school official" only if it performs an institutional function, is under direct school control on data use, and accepts redisclosure limits — [FERPA summary](https://open-exam-prep.com/study-guides/cipp-us/education-telecom-marketing/ferpa-and-edtech)
- [Primary] The FTC FAQ also points to PPRA, IDEA and state laws such as California's SOPIPA and laws in Oklahoma, Idaho and Arizona — [FTC FAQ](https://www.ftc.gov/business-guidance/resources/complying-coppa-frequently-asked-questions)

GDPR
- [Primary] Art. 8: consent-based processing for information society services needs parental authorisation below 16, and member states may lower this to no less than 13 — [GDPR Art. 8](https://gdpr-info.eu/art-8-gdpr/)
- [Secondary] Recital 18 exempts purely personal or household activity with no professional or commercial connection — [Recital 18](https://rgpd.com/gdpr/preamble/recital-18). Under CJEU Breyer (C-582/14), a dynamic IP address is personal data where the operator has legal means to identify the person — [Squire Patton Boggs](https://www.squirepattonboggs.com/~/media/files/insights/publications/2016/12/european-union-court-rules-that-ip-addresses-are-personal-data/ipaddressesarticle.pdf)
- [Secondary] The UK Children's Code covers online services "likely to be accessed by children" and stresses minimum collection and retention — [Fenwick](https://www.fenwick.com/insights/publications/the-ico-age-appropriate-design-code-of-practice-steps-to-take-in-2021-to-protect-childrens-privacy)

IRB and ethics
- [Secondary] The Common Rule applies to research conducted or supported by federal bodies; studies outside that are generally not bound by it — [UC Davis IRB](https://irb.ucdavis.edu/project-guidance/federal-funding); [AAMC](https://www.aamc.org/about-us/mission-areas/medical-research/common-rule). Only non-exempt human-subjects research needs IRB review under the rule — [OHRP](https://www.hhs.gov/ohrp/sites/default/files/OHRP-HHS-Learning-Module-Lesson4.pdf)
- [Primary] 45 CFR 46.104: (d)(1) exempts research in established educational settings on normal educational practices unlikely to harm learning of required content. (d)(2) covers tests, surveys, interviews and observation where identities are not readily determinable or risk is low, but for children (d)(2)(i)-(ii) are limited to tests or public observation without investigator participation, and (d)(2)(iii) is unavailable. (d)(3) benign interventions require an adult subject and is not listed for children — [45 CFR 46.104](https://www.law.cornell.edu/cfr/text/45/46.104)
- [Secondary] Access to some data is tied to institutional review: E-TRIALS requires an IRB exemption from a university or institution — [E-TRIALS](https://etrialstestbed.org/run-a-study/Disseminate)

### Inferences
Lowest-risk design, in order of importance:
1. **Compute in the browser and send nothing.** Static files only; no account, no backend, no database. This follows FAQ C.1 and, by analogy, F.5, though that FAQ concerns photos, so the analogy is mine.
2. **No third-party scripts.** No analytics, ads, session replay, or embedded video; self-host fonts and libraries. A third-party script can collect IP addresses from your visitors.
3. **Handle hosting logs.** Any web server sees IP addresses. Choose a host where logs can be disabled or kept briefly, and state this in a short notice. The internal-operations exception likely covers ordinary serving, and the 2025 rule's notice duty for that exception should be read before relying on it.
4. **Maths-only input.** Restrict the input to an expression grammar. A free-text box invites volunteered names (FAQ A.10), which can create actual knowledge.
5. **No LLM calls from the child path.** Sending student text to an API is a third-party disclosure, and the fully local design avoids this. If an LLM is added, gate it to adults or make it opt-in with a separate review.
6. **Consider a general-audience, adult-learner position.** Marketing and content count when the FTC decides whether a site is child-directed, per the amended definition. A tool aimed at grades 6-8 may be treated as child-directed even if free. Whether a no-revenue hobby site counts as "commercial" is unclear from these sources, so do not rely on that as a defence.
7. **Local history only.** If needed, keep progress in localStorage, with export under user control. Nothing reaches the developer, so it should be outside "collection", though this is my reading.
8. **Telemetry only by volunteered export.** If error data is wanted, let an adult press a button to view and send an anonymous sample. That then counts as a study, so do it only with adults at first.

If a teacher wants to use it: keep the no-collection design and share only a URL. Avoid accepting student rosters, grades or logs. Any record passed by a teacher could be a FERPA disclosure on the school's side and engages school policy and state law. District research offices usually have their own approval process (general knowledge, not sourced here).

Small studies:
- Adults recruited online avoid COPPA, FERPA and the Common Rule's child limits, and they are the easiest honest first study.
- With minors, expect to need a school or district's approval, parental consent and an IRB. A hobbyist is not legally bound by the Common Rule without federal support, but journals and schools usually want review, so voluntary review is prudent.
- For EU users, the household exemption probably does not cover a public site. Treat GDPR as applying if any IP or identifiers are processed, which again favours collecting nothing.

### Gaps
- The FAQ page has not been shown to reflect the 2025 amendments; its text predates them.
- Whether unmonetised hobby sites are "commercial" under COPPA, and whether a site with no revenue falls within the FTC Act, was not resolved. Ask a lawyer before relying on it.
- The status of Department of Education FERPA rulemaking in 2026 was not found. ED's guidance "Protecting Student Privacy While Using Online Educational Services" could not be retrieved.
- Journal policies on IRB for independent researchers, and costs of independent IRBs, were not found. Who can determine "exempt" status for a person with no institution was not resolved.
- GDPR territorial reach and EDPB or ICO primary text on IP logs and hobby sites were not read. State laws beyond those the FAQ names were not surveyed.
- The new FTC age-verification policy statement (February 2026, seen only in a vendor checklist) was not verified.

## What would a credible small evaluation look like for an individual developer?

### Takeaway
Two stages: first an offline diagnostic study on existing data using the metrics above, which needs no participants. Then a preregistered randomised trial with adults on a narrow skill, about 90-130 people per arm to detect a 0.3 SD proximal effect with a good pretest. A small study cannot detect effects like those in school trials, and it should say so.

### Cited Findings
- [Secondary] Kraft's benchmarks for causal studies with achievement outcomes: below 0.05 SD small, 0.05 to under 0.20 medium, 0.20 or more large, based on about 750 RCTs. Secondary summary, verify in the paper — [CGD summary](https://www.cgdev.org/node/3128013); [Kraft 2020](https://edworkingpapers.com/ai19-10)
- [Secondary] Kraft reports 36% of RCT effect sizes on standardised achievement outcomes are below 0.05 SD — [Kraft blog](https://www.matthewakraft.com/the-effect-size-benchmark-that-matters-most-education-interventions-often-fail). Simpson criticises the benchmarks, saying sample, comparison and measure all move effect sizes — [Durham repository](https://durham-repository.worktribe.com/OutputFile/1284413)
- [Primary] Realistic anchors: Khanmigo about 0.06-0.08 SD per year on a standardised test — [Oreopoulos and Low](https://edworkingpapers.com/ai26-1551). Cognitive Tutor about 0.2 SD in year 2 — [Mastery Learning in Practice](https://arxiv.org/pdf/1802.08616). Short lesson with a researcher-made test: 0.63 and upward — [Kestin et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC12179260/)
- [Primary] Bastani's key design feature: a later unassisted exam, without which GPT Base would have looked beneficial — [Bastani et al.](https://nmdprojects.net/teaching_resources/bastani_generative_ai_can_harm_learning.pdf)
- [Secondary] Online adult precedent: 274 Mechanical Turk learners with ChatGPT vs human hints in an open tutoring system, and a 77-person pilot in OATutor — [PLOS ONE](https://journals.plos.org/plosone/article?id=10.1371%2Fjournal.pone.0304013); [arXiv 2302.06871](https://arxiv.org/pdf/2302.06871)
- [Primary] Khanmigo's analysis clustered at the unit of randomisation and reports fragile inference with 53 clusters (p = 0.051 by wild bootstrap) — [Oreopoulos and Low](https://edworkingpapers.com/ai26-1551)

Sample sizes: my calculation, two-sided alpha .05, power .80, two-arm individual randomisation, per arm, with pretest-adjusted variance (1 minus r squared).

| True effect (SD) | No pretest | Pretest r = .5 | Pretest r = .7 |
|---|---:|---:|---:|
| 0.2 | 393 | 295 | 201 |
| 0.3 | 175 | 131 | 89 |
| 0.4 | 99 | 74 | 51 |
| 0.5 | 63 | 48 | 33 |
| 0.8 | 25 | 19 | 13 |

- Add 20-30% for attrition.
- One-group pre/post (no control): 19 people would detect 0.5 SD and 53 would detect 0.3 SD at r = .7, but this shows only that time passed, not that the tool caused anything.
- Classroom randomisation: with 25 per class and an intra-class correlation of .1 to .2, the design effect is 3.4 to 5.8, so class-level studies need several times more students and at least a few dozen classes. Randomise students within a class instead, if a school allows it. ICC values are assumed for illustration.

### Inferences
Recommended plan:

**Stage 0: offline diagnostic evaluation (cost: time only).**
- Register DataShop access and export Cog Tutor 2010 Equation Solving; get CogTutorBugs.
- Split by student and template, and freeze the rules.
- Report the six metrics, with two people independently coding about 200-400 sampled steps. A friend with maths-teaching experience would add credibility.
- Publish code and scores, but not DataShop data.

**Stage 1: think-aloud or usability check, 5-10 adults.** Measure whether people will enter steps at all, and watch for parse failures. The Khanmigo result makes this question central.

**Stage 2: adult randomised trial.**
- Participants: paid adults on a research panel, screened by a pretest for weakness in one narrow skill, such as linear equations with distribution or sign handling. Pretest screening matters because ceiling effects limited Kestin.
- Arms: the same practice problems and interface, with diagnostic feedback vs correct/incorrect only. Keep it to one variable. A third arm using a guarded LLM tutor would be interesting but triples the sample.
- Procedure: pretest, 20-30 minutes of practice, immediate posttest with no help, and a delayed posttest at 3-7 days.
- Tests: isomorphic parallel forms, counterbalanced, with transfer items, and scored blind by machine or by a second person.
- Primary outcome: delayed unassisted score with pretest as covariate.
- Secondary: time, attrition, step-entry rate, and whether bugs disappear on later items.
- Target: about 100 per arm detects 0.3 SD if the pretest correlates about .7 with the outcome, or about 0.35-0.4 SD if it correlates about .5. Budget is around 200 people for 45 minutes plus a follow-up; panel pricing was not researched.

**Credibility rules:**
- Preregister hypotheses, primary outcome, exclusions and stopping rule before collecting data.
- Publish effect size and confidence interval, including null results.
- Report dropouts and do intention-to-treat analysis.
- Do not claim generalisation to K-12 from adult panels.
- Do not compare your effect size to a standardised-test study, since proximal tests inflate effects, as Simpson's critique implies.
- Disclose that you are the tool's developer and evaluator, since developer-run evaluations carry a known conflict of interest.

**Stage 3 (only if Stage 2 is positive): one consenting school or tutoring programme,** with students randomised within class, a review process, parental consent and de-identified outcomes.

### Gaps
- Panel costs and data-quality issues for online maths studies were not researched.
- Published test-retest reliability for a suitable short algebra instrument was not found. An instrument with a known pretest-posttest correlation would firm up the table; r = .5-.7 is assumed.
- ICC values for short algebra outcomes were assumed, not sourced.
- Kraft's cutoffs came from a secondary summary, and the original article was not read.
