import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// DATA MODELS
// ═══════════════════════════════════════════════════════════════════════════════

enum Difficulty { beginner, intermediate, advanced }
enum QuestionTag { mustKnow, frequentlyAsked, highImpact, normal }

extension DifficultyLabel on Difficulty {
  String get label {
    switch (this) {
      case Difficulty.beginner: return "Beginner";
      case Difficulty.intermediate: return "Intermediate";
      case Difficulty.advanced: return "Advanced";
    }
  }
  Color get color {
    switch (this) {
      case Difficulty.beginner: return const Color(0xFF10B981);
      case Difficulty.intermediate: return const Color(0xFFF59E0B);
      case Difficulty.advanced: return const Color(0xFFEF4444);
    }
  }
}

extension TagLabel on QuestionTag {
  String get label {
    switch (this) {
      case QuestionTag.mustKnow: return "Must Know";
      case QuestionTag.frequentlyAsked: return "Frequent";
      case QuestionTag.highImpact: return "High Impact";
      case QuestionTag.normal: return "";
    }
  }
  Color get color {
    switch (this) {
      case QuestionTag.mustKnow: return const Color(0xFFEF4444);
      case QuestionTag.frequentlyAsked: return const Color(0xFF6366F1);
      case QuestionTag.highImpact: return const Color(0xFF10B981);
      case QuestionTag.normal: return Colors.transparent;
    }
  }
}

class DSQuestion {
  final String question;
  final String shortAnswer;
  final String deepExplanation;
  final List<String> followUps;
  final String? howToAnswer;
  final String? commonMistake;
  final String? interviewerInsight;
  final Difficulty difficulty;
  final QuestionTag tag;
  bool isReviewed;

  DSQuestion({
    required this.question,
    required this.shortAnswer,
    required this.deepExplanation,
    required this.followUps,
    this.howToAnswer,
    this.commonMistake,
    this.interviewerInsight,
    this.difficulty = Difficulty.intermediate,
    this.tag = QuestionTag.normal,
    this.isReviewed = false,
  });
}

class DSTopicSection {
  final String title;
  final String subtitle;
  final String emoji;
  final Color color;
  final List<DSQuestion> questions;

  const DSTopicSection({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.color,
    required this.questions,
  });

  int get reviewedCount => questions.where((q) => q.isReviewed).length;
}

// ═══════════════════════════════════════════════════════════════════════════════
// KNOWLEDGE BASE
// ═══════════════════════════════════════════════════════════════════════════════

final List<DSTopicSection> dsTopics = [
  DSTopicSection(
    title: "Python for Data Science",
    subtitle: "Core syntax, Pandas, NumPy, OOP",
    emoji: "🐍",
    color: const Color(0xFF3B82F6),
    questions: [
      DSQuestion(
        question: "What is the difference between a Python list and a NumPy array?",
        shortAnswer: "NumPy arrays are homogeneous, memory-efficient, and support vectorized operations. Python lists are heterogeneous and significantly slower for numerical computation.",
        deepExplanation: "Python List:\n• Can hold mixed types (int, str, float, objects)\n• Dynamic sizing, stored as pointers\n• Iteration via Python interpreter loop (slow)\n• No built-in broadcasting or vectorized ops\n\nNumPy Array:\n• Fixed dtype, stored in contiguous memory blocks\n• C-level speed via vectorized operations\n• Supports broadcasting across dimensions\n• Mathematical operations apply element-wise without loops\n\nBenchmark example: Summing 1M elements — NumPy is roughly 100x faster than a Python loop. This gap matters enormously in data pipelines.",
        followUps: [
          "What is broadcasting in NumPy?",
          "What is the difference between .copy() and a view?",
          "When would you choose a list over an array?",
        ],
        commonMistake: "Using Python loops to iterate over arrays instead of vectorized operations. If you're writing 'for x in array', you're almost certainly doing it wrong.",
        difficulty: Difficulty.beginner,
        tag: QuestionTag.frequentlyAsked,
      ),
      DSQuestion(
        question: "Explain the difference between apply(), map(), and applymap() in Pandas.",
        shortAnswer: "map() is for Series element-wise transformation. apply() works on Series or DataFrame row/column-wise. applymap() (now map() in Pandas 2.1+) applies element-wise across an entire DataFrame.",
        deepExplanation: "Series.map(func):\n→ Transforms each element. Best for substitution via dict or simple function.\n\nSeries.apply(func):\n→ Like map but handles complex functions returning scalars or Series.\n\nDataFrame.apply(func, axis=0/1):\n→ axis=0: applies function down columns\n→ axis=1: applies function across rows (returns transformed Series)\n\nDataFrame.applymap(func) [deprecated in Pandas 2.1+, use .map()]:\n→ Applies element-wise to every cell in the DataFrame\n\nPerformance rule: Vectorized ops (df['col'] * 2) > apply() > applymap(). Never use apply() for simple math.",
        followUps: [
          "How do you handle missing values in Pandas?",
          "What is the difference between merge() and join()?",
          "How would you optimize a slow groupby operation?",
        ],
        commonMistake: "Using apply(lambda x: x * 2) for simple arithmetic. df['col'] * 2 is 10-50x faster and more readable.",
        difficulty: Difficulty.intermediate,
        tag: QuestionTag.mustKnow,
      ),
      DSQuestion(
        question: "What are Lambda functions in Python and when should you use them?",
        shortAnswer: "Lambda functions are anonymous, single-expression functions. Use them for short, throwaway operations — primarily inside map(), filter(), sorted(), or Pandas apply().",
        deepExplanation: "Syntax: lambda arguments: expression\n\nExamples:\nsquare = lambda x: x ** 2\nsorted(data, key=lambda x: x['age'])\ndf['col'].apply(lambda x: x.strip().lower())\n\nWhen to use:\n• Short operations not worth naming\n• Inline with higher-order functions\n• Simple key functions for sorting\n\nWhen NOT to use:\n• Logic requiring multiple statements\n• Reusable logic (use def instead)\n• Complex transformations (readability matters)\n\nPEP 8 discourages assigning lambdas to variables (square = lambda x: x**2). Use def for named functions.",
        followUps: [
          "What is the difference between map() and list comprehension?",
          "What are decorators in Python?",
          "How do closures work in Python?",
        ],
        difficulty: Difficulty.beginner,
        tag: QuestionTag.frequentlyAsked,
      ),
      DSQuestion(
        question: "What is the difference between shallow copy and deep copy in Python?",
        shortAnswer: "Shallow copy creates a new object but references the same nested objects. Deep copy creates a fully independent copy of the object and all objects it references.",
        deepExplanation: "import copy\n\nShallow copy (copy.copy() or list[:]):\n→ New outer container created\n→ Inner objects still shared (same memory reference)\n→ Modifying nested mutable objects affects the original\n\nDeep copy (copy.deepcopy()):\n→ Recursively copies all nested objects\n→ Completely independent from original\n→ Slower and more memory-intensive\n\nRelevance in DS:\n• Copying DataFrames: df.copy() is always deep for DataFrames\n• NumPy views vs copies: arr[::2] is a view, arr[::2].copy() is independent\n• Avoid unintended mutations when preprocessing datasets",
        followUps: [
          "What is the difference between = and .copy() in Pandas?",
          "What is a NumPy view versus a copy?",
        ],
        difficulty: Difficulty.intermediate,
        tag: QuestionTag.normal,
      ),
    ],
  ),
  DSTopicSection(
    title: "Statistics & Probability",
    subtitle: "Distributions, hypothesis testing, inference",
    emoji: "📊",
    color: const Color(0xFF6366F1),
    questions: [
      DSQuestion(
        question: "What is a p-value and how do you interpret it?",
        shortAnswer: "A p-value is the probability of observing results at least as extreme as your data, assuming the null hypothesis is true. It does NOT measure the probability that the null hypothesis is true.",
        deepExplanation: "In hypothesis testing:\n• H₀ (null hypothesis): No effect / no difference\n• H₁ (alternative): There is an effect\n\nThe p-value answers: 'If H₀ were true, how likely is this data?'\n\n• p < 0.05 → Reject H₀ (statistically significant at 5% level)\n• p ≥ 0.05 → Fail to reject H₀\n\nCritical nuance:\n→ Statistical significance ≠ practical significance\n→ With huge sample sizes, trivial differences become 'significant'\n→ p-value does not measure effect size\n\nAlways report effect size (Cohen's d, r²) alongside p-values.",
        followUps: [
          "What is the difference between Type I and Type II errors?",
          "What is statistical power?",
          "What is the multiple testing problem?",
          "What is a confidence interval?",
        ],
        commonMistake: "Saying 'the p-value is the probability that the null hypothesis is true.' This is fundamentally wrong. The p-value is about the data given H₀, not H₀ given the data.",
        interviewerInsight: "Interviewers almost always follow up with Type I/II error questions here. Know the difference cold.",
        difficulty: Difficulty.intermediate,
        tag: QuestionTag.mustKnow,
      ),
      DSQuestion(
        question: "Explain the Bias-Variance Tradeoff.",
        shortAnswer: "Bias is error from overly simple assumptions (underfitting). Variance is error from sensitivity to training data fluctuations (overfitting). A good model minimizes both.",
        deepExplanation: "Total Error = Bias² + Variance + Irreducible Noise\n\nHigh Bias (Underfitting):\n→ Model too simple, misses real patterns\n→ Low training AND test performance\n→ Example: Linear regression on a quadratic relationship\n\nHigh Variance (Overfitting):\n→ Model too complex, memorizes noise\n→ High training, low test performance\n→ Example: Unpruned decision tree on small dataset\n\nReducing Bias: More complex model, better features, more data\nReducing Variance: Regularization (L1/L2), dropout, ensemble methods, more data, cross-validation\n\nThe key insight: These goals are often in tension — improving one worsens the other.",
        followUps: [
          "How does regularization reduce variance specifically?",
          "What is L1 vs L2 regularization?",
          "How do ensemble methods help?",
          "What is the sweet spot between bias and variance?",
        ],
        howToAnswer: "Draw the U-shaped test error curve in your mind. Start at high bias (left), show test error dropping as complexity increases, then rising again as variance takes over. Place your model at the minimum.",
        difficulty: Difficulty.intermediate,
        tag: QuestionTag.mustKnow,
      ),
      DSQuestion(
        question: "What is the Central Limit Theorem and why does it matter in data science?",
        shortAnswer: "The CLT states that the distribution of sample means approaches a normal distribution as sample size increases, regardless of the population's distribution. This underpins most statistical inference.",
        deepExplanation: "Formal statement: Given a population with mean μ and finite variance σ², the distribution of sample means X̄ from samples of size n approaches N(μ, σ²/n) as n → ∞.\n\nWhy it matters in practice:\n1. Enables parametric tests (t-tests, ANOVA) on non-normal data with large n\n2. Justifies confidence interval construction\n3. Foundation for A/B testing analysis\n4. Explains why many real-world metrics are approximately normal\n\nRule of thumb: n ≥ 30 is typically sufficient for the CLT to apply, unless the underlying distribution is very skewed.\n\nDS application: When analyzing experiment results, you don't need users to be normally distributed — their aggregated metrics will be.",
        followUps: [
          "What sample size is needed for CLT to apply?",
          "Does CLT apply to all distributions?",
          "How does CLT relate to A/B testing?",
        ],
        difficulty: Difficulty.intermediate,
        tag: QuestionTag.highImpact,
      ),
      DSQuestion(
        question: "What is the difference between correlation and causation?",
        shortAnswer: "Correlation means two variables move together statistically. Causation means one variable directly causes changes in another. Correlation never implies causation without controlled experimentation.",
        deepExplanation: "Correlation: Statistical relationship between variables (Pearson r, Spearman ρ)\n→ Range: -1 to +1\n→ Symmetric: corr(X,Y) = corr(Y,X)\n→ Can be spurious (ice cream sales & drowning rates)\n\nCausation requires:\n1. Correlation (necessary but not sufficient)\n2. Temporal precedence (cause precedes effect)\n3. Elimination of confounders\n4. Plausible mechanism\n\nHow to establish causation:\n→ Randomized Controlled Trials (RCTs) — gold standard\n→ A/B testing\n→ Difference-in-Differences\n→ Instrumental Variables\n→ Regression Discontinuity Design\n\nDS implication: Predictive models can exploit correlations. Causal models are needed for interventions.",
        followUps: [
          "What is a confounding variable?",
          "How does A/B testing establish causation?",
          "What is Simpson's Paradox?",
        ],
        difficulty: Difficulty.beginner,
        tag: QuestionTag.frequentlyAsked,
      ),
    ],
  ),
  DSTopicSection(
    title: "Machine Learning",
    subtitle: "Algorithms, model selection, evaluation",
    emoji: "🤖",
    color: const Color(0xFF10B981),
    questions: [
      DSQuestion(
        question: "What is overfitting and how do you prevent it?",
        shortAnswer: "Overfitting occurs when a model performs well on training data but poorly on unseen data — it memorized noise instead of learning underlying patterns.",
        deepExplanation: "Detection:\n• Training accuracy significantly higher than validation accuracy\n• Loss curves diverge after initial convergence\n• Model performs worse on any new data\n\nPrevention strategies:\n1. Regularization — L1 (Lasso) adds |w| penalty, L2 (Ridge) adds w² penalty\n2. Dropout — randomly zero out neurons during training (deep learning)\n3. Early stopping — halt training when val loss stops improving\n4. Cross-validation — k-fold to get reliable performance estimates\n5. More training data — generally the best solution when available\n6. Data augmentation — artificially expand training set\n7. Simpler model — reduce parameters, depth, or features\n8. Ensemble methods — bagging reduces variance (Random Forest)",
        followUps: [
          "How is overfitting different from high variance?",
          "What is dropout and how does it work mechanically?",
          "Explain k-fold cross-validation.",
          "What is early stopping?",
        ],
        howToAnswer: "Mention BOTH detection (train vs val curves) AND at least 4 prevention techniques. Interviewers want to see depth, not just 'add more data.'",
        commonMistake: "Only saying 'get more data.' That's one answer. Always mention regularization, cross-validation, and early stopping as a complete response.",
        difficulty: Difficulty.intermediate,
        tag: QuestionTag.mustKnow,
      ),
      DSQuestion(
        question: "How does a Random Forest differ from a single Decision Tree?",
        shortAnswer: "Random Forest is an ensemble of many decision trees trained on random data and feature subsets. It dramatically reduces variance compared to a single tree through bagging and feature randomization.",
        deepExplanation: "Decision Tree:\n• Single tree grown on full dataset\n• High variance (sensitive to training data)\n• Low bias (flexible enough to fit complex patterns)\n• Easily interpretable\n• Prone to overfitting without pruning\n\nRandom Forest:\n• N trees, each on a bootstrapped sample (bagging)\n• At each split: only random subset of features considered (feature randomization)\n• Prediction: majority vote (classification) or mean (regression)\n• Decorrelates trees — errors cancel out\n• Feature importance via mean decrease in node impurity\n\nKey hyperparameters: n_estimators, max_depth, min_samples_split, max_features, max_samples",
        followUps: [
          "What is bagging vs boosting?",
          "How does XGBoost improve on Random Forest?",
          "How do you extract feature importances?",
          "When would you choose a single decision tree?",
        ],
        interviewerInsight: "Almost always followed by 'When would you prefer a single decision tree?' Answer: when interpretability is critical (medical, legal, compliance), on small datasets, or when latency is a constraint.",
        difficulty: Difficulty.intermediate,
        tag: QuestionTag.frequentlyAsked,
      ),
      DSQuestion(
        question: "Explain the difference between Bagging and Boosting.",
        shortAnswer: "Bagging trains models in parallel on random data subsets to reduce variance. Boosting trains models sequentially where each model corrects previous errors, reducing bias.",
        deepExplanation: "Bagging (Bootstrap Aggregating):\n→ Parallel training on bootstrapped samples\n→ Models are independent (no information passed between them)\n→ Final prediction: average or majority vote\n→ Reduces variance (overfitting)\n→ Stable on noisy data\n→ Example: Random Forest\n\nBoosting:\n→ Sequential training\n→ Each model focuses on samples previous models got wrong\n→ Models are weighted by accuracy\n→ Reduces bias (underfitting)\n→ Higher accuracy potential but sensitive to noise/outliers\n→ Examples: AdaBoost, Gradient Boosting, XGBoost, LightGBM, CatBoost\n\nCheat sheet:\n→ High variance problem → Bagging\n→ High bias problem → Boosting\n→ Noisy data → Bagging safer",
        followUps: [
          "What is XGBoost and how does it differ from Gradient Boosting?",
          "What hyperparameters to tune in XGBoost?",
          "Why is boosting risky on noisy data?",
        ],
        difficulty: Difficulty.intermediate,
        tag: QuestionTag.frequentlyAsked,
      ),
      DSQuestion(
        question: "What evaluation metrics do you use for classification problems?",
        shortAnswer: "Accuracy, Precision, Recall, F1-Score, ROC-AUC. The right metric depends entirely on the business problem — especially the cost of false positives vs false negatives.",
        deepExplanation: "Core metrics:\n\nAccuracy = (TP+TN)/(TP+TN+FP+FN)\n→ Misleading with class imbalance\n\nPrecision = TP/(TP+FP)\n→ 'Of all positives I predicted, how many were correct?'\n→ Use when FP is costly (spam filter: don't block real emails)\n\nRecall = TP/(TP+FN)\n→ 'Of all actual positives, how many did I catch?'\n→ Use when FN is costly (cancer detection: don't miss real cases)\n\nF1 = 2 × (Precision × Recall)/(Precision + Recall)\n→ Harmonic mean, balances both\n→ Good for imbalanced classes\n\nROC-AUC:\n→ Model's ability to discriminate between classes\n→ Threshold-agnostic\n→ 0.5 = random, 1.0 = perfect\n\nFor imbalanced data: Prefer Precision-Recall AUC over ROC-AUC.",
        followUps: [
          "What is a confusion matrix?",
          "When would you optimize for recall over precision?",
          "What is PR-AUC and when is it better than ROC-AUC?",
          "How do you handle class imbalance?",
        ],
        howToAnswer: "Never just say 'accuracy.' Always frame your metric choice around the business cost of errors. This shows maturity.",
        difficulty: Difficulty.intermediate,
        tag: QuestionTag.mustKnow,
      ),
    ],
  ),
  DSTopicSection(
    title: "SQL for Data Science",
    subtitle: "Joins, aggregations, window functions",
    emoji: "🗄️",
    color: const Color(0xFFF59E0B),
    questions: [
      DSQuestion(
        question: "Explain the different types of SQL JOINs.",
        shortAnswer: "INNER JOIN returns matching rows from both tables. LEFT JOIN returns all left rows plus matches. RIGHT JOIN is the reverse. FULL OUTER JOIN returns everything. CROSS JOIN gives a Cartesian product.",
        deepExplanation: "INNER JOIN:\n→ Only rows with matching keys in BOTH tables\n→ Most common join type\n\nLEFT (OUTER) JOIN:\n→ All rows from left table + matched rows from right\n→ Right side NULL where no match\n\nRIGHT (OUTER) JOIN:\n→ Mirror of LEFT JOIN\n→ All rows from right table\n\nFULL OUTER JOIN:\n→ All rows from both tables\n→ NULLs on either side where no match\n\nCROSS JOIN:\n→ Every row from A × every row from B\n→ Result: n × m rows\n→ Use carefully — can produce massive tables\n\nSELF JOIN:\n→ Table joined with itself\n→ Useful for hierarchies, org charts, finding pairs\n\nCritical trap: NULL keys never match in any JOIN type.",
        followUps: [
          "What is the difference between WHERE and HAVING?",
          "How do you find duplicate rows in SQL?",
          "What is a self join used for?",
        ],
        howToAnswer: "Always use a concrete example (Orders + Customers). Explain what rows survive each join. Mention the NULL trap — it shows you've worked with real data.",
        difficulty: Difficulty.beginner,
        tag: QuestionTag.mustKnow,
      ),
      DSQuestion(
        question: "What are Window Functions in SQL? Give an example.",
        shortAnswer: "Window functions perform calculations across a related set of rows without collapsing them like GROUP BY does. The result is added as a new column alongside existing rows.",
        deepExplanation: "Syntax:\nfunction() OVER (PARTITION BY col ORDER BY col ROWS/RANGE BETWEEN ...)\n\nCommon functions:\n\nROW_NUMBER(): Unique sequential integer per partition\nRANK(): Rank with gaps for ties (1,1,3)\nDENSE_RANK(): Rank without gaps (1,1,2)\nLAG(col, n): Value n rows before current row\nLEAD(col, n): Value n rows after current row\nSUM/AVG/COUNT OVER(): Running totals or partition aggregates\nNTILE(n): Divide rows into n equal buckets\nFIRST_VALUE/LAST_VALUE: First or last value in window\n\nExample — salary vs department average:\nSELECT\n  name,\n  dept,\n  salary,\n  AVG(salary) OVER (PARTITION BY dept) AS dept_avg,\n  salary - AVG(salary) OVER (PARTITION BY dept) AS diff_from_avg\nFROM employees;\n\nWindow functions cannot appear in WHERE — use a CTE or subquery instead.",
        followUps: [
          "Difference between ROW_NUMBER() and RANK()?",
          "How do you calculate a 7-day rolling average in SQL?",
          "Can you use window functions in WHERE clause? Why not?",
        ],
        interviewerInsight: "Window functions are a strong signal of SQL maturity. Mentioning LAG/LEAD for time-series analysis, or NTILE for percentile buckets, makes a strong impression.",
        difficulty: Difficulty.advanced,
        tag: QuestionTag.highImpact,
      ),
      DSQuestion(
        question: "What is the difference between WHERE and HAVING in SQL?",
        shortAnswer: "WHERE filters rows BEFORE aggregation. HAVING filters groups AFTER aggregation. You cannot use aggregate functions in WHERE.",
        deepExplanation: "WHERE:\n→ Filters individual rows before any grouping\n→ Applied to base table data\n→ Cannot reference aggregate functions\n→ Executed before GROUP BY\n\nHAVING:\n→ Filters groups after GROUP BY and aggregation\n→ Can reference aggregate functions\n→ Executed after GROUP BY\n\nExample:\nSELECT dept, AVG(salary) as avg_sal\nFROM employees\nWHERE hire_date > '2020-01-01'  -- filters rows first\nGROUP BY dept\nHAVING AVG(salary) > 70000;    -- then filters groups\n\nSQL execution order: FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT",
        followUps: [
          "What is the SQL execution order?",
          "Can you use column aliases from SELECT in WHERE?",
          "How do you filter on a window function result?",
        ],
        difficulty: Difficulty.beginner,
        tag: QuestionTag.frequentlyAsked,
      ),
    ],
  ),
  DSTopicSection(
    title: "Project & Case Study",
    subtitle: "Explain your ML projects confidently",
    emoji: "💼",
    color: const Color(0xFFEC4899),
    questions: [
      DSQuestion(
        question: "Walk me through a Data Science project you've worked on.",
        shortAnswer: "Use a structured narrative: Problem → Data → Approach → Model → Evaluation → Impact. Keep it under 3 minutes. Quantify everything.",
        deepExplanation: "The 9-part structure:\n\n1. Problem Statement\n→ What business problem were you solving?\n→ Why did it matter?\n\n2. Dataset\n→ Size, source, time period\n→ Key features, any messiness?\n\n3. EDA\n→ Key distributions, correlations, anomalies found\n\n4. Preprocessing\n→ Missing values, encoding, scaling, feature engineering\n\n5. Modeling\n→ Which models? Why those? What baseline?\n\n6. Evaluation\n→ Metrics used — and WHY those metrics\n\n7. Results\n→ Quantified improvement over baseline\n→ 'Precision improved from 71% to 89%'\n\n8. Deployment/Impact\n→ Was it deployed? How?\n→ What business impact did it create?\n\n9. Challenges\n→ What went wrong?\n→ How did you solve it?\n→ What would you do differently?",
        followUps: [
          "Why did you choose that metric over accuracy?",
          "How did you handle class imbalance?",
          "How would you improve this with more time?",
          "Was the model deployed? How did you monitor it?",
        ],
        howToAnswer: "Quantify everything. Don't say 'the model improved.' Say 'precision improved from 71% to 89%, reducing false positives by 40%, saving the team 6 hours of manual review per week.'",
        interviewerInsight: "'Why that metric?' is almost guaranteed as a follow-up. Know the business reason for your evaluation choice before walking in.",
        difficulty: Difficulty.intermediate,
        tag: QuestionTag.mustKnow,
      ),
      DSQuestion(
        question: "How did you handle class imbalance in your project?",
        shortAnswer: "Acknowledge the imbalance, explain detection (class distribution check), then cover techniques: resampling (SMOTE/undersampling), class weights, threshold tuning, and appropriate metrics.",
        deepExplanation: "Step 1 — Detect it:\n→ Check class distribution: df['target'].value_counts()\n→ If minority class < 10-15%, imbalance is a concern\n\nStep 2 — Choose a strategy:\n\nData-level:\n→ Oversampling: SMOTE (synthetic minority samples)\n→ Undersampling: RandomUnderSampler\n→ Combined: SMOTEENN\n\nAlgorithm-level:\n→ class_weight='balanced' in sklearn\n→ scale_pos_weight in XGBoost\n\nThreshold-level:\n→ Move decision threshold from 0.5\n→ Optimize on Precision-Recall curve\n\nEvaluation:\n→ Never use accuracy for imbalanced data\n→ Use F1, Precision-Recall AUC, or G-Mean\n\nStep 3 — Validate:\n→ Stratified k-fold ensures each fold has similar class distribution",
        followUps: [
          "What is SMOTE and how does it work?",
          "What is stratified k-fold cross-validation?",
          "When would you prefer undersampling over oversampling?",
        ],
        difficulty: Difficulty.intermediate,
        tag: QuestionTag.highImpact,
      ),
    ],
  ),
  DSTopicSection(
    title: "HR & Behavioral",
    subtitle: "Communication, confidence, self-presentation",
    emoji: "🧠",
    color: const Color(0xFF8B5CF6),
    questions: [
      DSQuestion(
        question: "Why do you want to pursue Data Science?",
        shortAnswer: "Answer should reflect genuine curiosity about data, a specific catalyst moment, and a clear vision — not 'it pays well' or 'it's the future.'",
        deepExplanation: "Strong answer structure:\n\n1. Origin story\n→ First moment data fascinated you specifically\n→ Concrete, not vague ('during my internship, I saw...')\n\n2. What you love about it\n→ Pattern discovery, statistical thinking, the blend of math + code + business\n\n3. Proof\n→ Project, course, or experience that deepened the commitment\n\n4. Future direction\n→ Where you want to take this — NLP, MLOps, product analytics, research?\n\nWeak: 'Data science is the future and I enjoy working with numbers.'\n\nStrong: 'During my internship, I noticed the marketing team made decisions based on gut feeling. I built a simple churn model that identified at-risk customers 3 weeks early — that concrete impact is what hooked me. Since then I've been building toward roles where data directly shapes product decisions.'",
        followUps: [
          "What are your strengths as a data scientist?",
          "Where do you see yourself in 3 years?",
          "What is your biggest weakness?",
        ],
        howToAnswer: "Use STAR even here. Situation (before data science) → Task (the problem you noticed) → Action (what you built or learned) → Result (what clicked and why you committed).",
        difficulty: Difficulty.beginner,
        tag: QuestionTag.frequentlyAsked,
      ),
      DSQuestion(
        question: "Tell me about a challenge you faced in a project and how you solved it.",
        shortAnswer: "Use STAR method. The challenge should be real and technical. Your response should show structured problem-solving. The result must be quantified.",
        deepExplanation: "STAR Framework:\n\nSituation (10%):\n→ Brief context. What project, what stage.\n\nTask (10%):\n→ What was YOUR specific responsibility?\n\nAction (70% — this is the answer):\n→ What specifically did YOU do?\n→ What options did you consider?\n→ Why did you choose this approach?\n→ What did you learn while solving it?\n\nResult (10%):\n→ Quantified outcome\n→ What you'd do differently\n\nGreat DS challenge examples:\n→ Severe class imbalance (1:100 ratio) — used SMOTE + changed metric\n→ Missing 30% of key feature — imputation strategy decision\n→ Model worked in dev, failed in production — data drift\n→ Stakeholder rejected model — built SHAP explainability layer\n\nAlways end with: 'What I learned from this changed how I approach X.'",
        followUps: [
          "What would you do differently today?",
          "How did you communicate the issue to stakeholders?",
          "How did this experience change your process?",
        ],
        howToAnswer: "Pick a challenge showing both technical depth AND communication. Purely technical answers miss the 'can they work with people' signal.",
        difficulty: Difficulty.beginner,
        tag: QuestionTag.mustKnow,
      ),
    ],
  ),
];
