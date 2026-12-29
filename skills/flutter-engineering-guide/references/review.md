# Reviewing an existing app

Find out what the app must do before you read how it is built. Then check every rule, starting with the code that the rest stands on.

Read this before you review or refactor code that exists. To review one pull request, go to [Reviewing one change](#review-change). This page is proposed: it comes from one review of one app and one of a pull request, and it will change as more reviews use it.

<a id="review-claims"></a>
## What is written is a claim. Read it anyway.

A review compares what the app must do with how it is built. If you learn the first from the second, you compare the code with itself, and it passes.

So treat what is written, in code, in a comment or in a document, as a claim to check and not as a reason for a design. That does not mean you may skip it. A document is still the fastest way to learn what was meant.

<a id="review-facts"></a>
## Before you read the code

1. **List the modules from what the user does.** Write the list before you open a folder, and have a person confirm it. A folder is how someone once split the code. One folder may hold two modules, and one module may be spread over three folders.
2. **Read the sources in this order, for each module:** the API contract and the requirement documents, then the design file, then the running app, then the code. For a module with screens, the design file is required. Note the date you read it. If you brief other readers, name all four sources in the brief.
3. **Check where a source came from before you rank it.** A file named like a recorded reply is one only if it says who recorded it and when. See [test-service-recorded](testing.md#test-service-recorded).
4. **Ask a person only what the four sources do not answer.** Then ask as [the page for agents](agents.md#agent-how) says.
5. **Write the module's words in `CONTEXT.md`** before its first code step. A name fixed before the words are agreed gets fixed again. See [name-domain-words](naming.md#name-domain-words).

Mark each thing you worked out and did not read as inferred.

<a id="review-rules"></a>
## The rule check

6. **Review shared code first, then each feature.** A feature inherits the faults of what it stands on, and cannot fix them.
7. **Fill one row for every rule in the guide.** Mark it holds, broken or does not apply, and give the rule id, the file and the line for each break. Open every page, not the ones you expect to be broken. Take each id from its page and not from memory. File no step until the table is full.
8. **Search the whole app for each break.** If it repeats, it is one step for the whole app, with a lint where a machine can check it: see [flow-lint-over-prose](workflow.md#flow-lint-over-prose). If it does not, it is a step for that feature.
9. **Ask of each break whether the rule is wrong here or was applied badly.** The second is far more common. If you think it is the first, [stop and ask](agents.md#agent-triggers).
10. **Apply the same rules to the documents the code depends on.** Each fact has one home, as in [data-one-owner](data.md#data-one-owner). Each thing has one word, as in [name-domain-words](naming.md#name-domain-words). Nothing dead stays, as in [style-delete-unused](style.md#style-delete-unused), and the current text holds no history.

**Good**

```text
| Rule             | Payments              | Where                         |
|------------------|-----------------------|-------------------------------|
| arch-one-path    | holds                 |                               |
| err-return-result| broken, app-wide (14) | data/repository_base.dart:31  |
| nav-id-in-path   | does not apply        | no route takes an id          |
```

**Bad**

```text
Payments breaks the layering and error handling rules in several places.
```

The bad one cannot be checked, and nobody can tell which rules were never looked at.

<a id="review-steps"></a>
## The steps

11. **Give each step one purpose,** as in [flow-small-prs](workflow.md#flow-small-prs). Its issue holds the facts, the rule ids it fixes, the target design, how to tell it is done, the behaviour that must not change, and the files it touches.
12. **Run steps that share a file one after another,** each from the base branch after the one before it has merged. The list of files in each issue shows the overlap before any work starts. A rename touches many files, so it runs alone.
13. **Pin today's behaviour with tests before a step changes it.** If the behaviour looks like a bug, file it as its own issue. Do not fix it inside a refactor.
14. **Give whoever does a step its issue and the guide, and nothing else.** That keeps the step inside its scope. Whoever reviews a step does not merge it.

<a id="review-after"></a>
## After each module

15. **Run the app and walk the module's screens.** Tests and analysis do not show that the parts fit together. If you cannot run the app, ask a person to.
16. **State the result of a check as [the page for agents](agents.md#agent-claims) says:** who ran it, on which commit, and when.
17. **Write the summary last,** from the facts and the rule table, not from folder names. Keep the counts as you go: steps, pull requests, rebases, and what a person corrected. [Note each correction as a lesson](contribute.md#contribute-note).

<a id="review-change"></a>
## Reviewing one change

The steps above are for a whole app. A pull request is one change. What its review is for follows from five facts.

1. **The author reads the code as what they meant. You read only what is there.** That is what a reviewer adds, and you lose it if you learn what was asked from the diff.
2. **A review can show that a fault is there. It can never show that none is left.** The same holds for [tests](testing.md#test-facts). So look first where a fault costs the most.
3. **A fault is cheapest to fix before the merge, and so is code to delete.** After the merge, other code is built on both.
4. **A machine reads every line each time. You do not.** Leave to the lints and the tests what they check. Spend your attention on what they cannot: whether this is the right change, and whether all of it is needed.
5. **A review ends when a person decides.** A finding that nobody can act on is worth nothing, however true it is.

The steps follow from the facts. They run from the dearest fault to the cheapest.

18. **Read the ticket and the design before the diff.** From fact 1. Then write, in one sentence, the decision the change makes. If you cannot, ask the author before you go on.
19. **Name the source and the reader of each new branch, string and state.** From facts 1 and 3. The source is the line of the ticket or the design that asks for it. The reader is the code that can reach it. What has no source, or no reader, is a finding: see [yagni-wait-for-need](yagni.md#yagni-wait-for-need).
20. **Try the cases the author's tests do not.** From fact 2. A fresh start, a failure, an empty answer and a second visit are where a change most often breaks. For each value the change keeps, say what it holds in each of them.
21. **Ask what can be deleted with the behaviour unchanged.** From fact 3. Do not guess. Delete it, build, and run the tests. Report the run as [the page for agents](agents.md#agent-claims) says.
22. **Check the rules on the files the change touches, each rule by its reason.** From fact 4. Open every page, as step 7 says, and leave to a lint what its `Checked by` line names. A rule's sample shows one shape, and its reason covers every shape: a flag kept in memory is a second copy of a fact as much as a field is. Before you cite a rule, check that its reason holds here. If the words and the reason point different ways, follow the reason and say so. In the report, name only the rules that are broken. The table of step 7 is for a whole app.
23. **Give each finding a fix, and say who decides it.** From fact 5. A finding holds what the user or the next reader will meet, the rule id if there is one, the file and line, and the change that resolves it. Do not sort findings by size, because a small finding is one that people skip. Sort them by who decides:
    - **Against the ticket:** the change does not do what was asked, or it does harm. The author fixes it before the merge.
    - **Free:** the behaviour stays the same and the tests show it. Nobody needs to decide.
    - **Scope:** it changes what the app does. The lead decides.
    - **Design:** it changes what the user sees. The designer decides.
24. **Then step back from the diff.** From fact 2. Steps 18 to 23 look only at the change, and a change can be right in itself and still bad, because of a decision made somewhere else. Read what the change stands on and what stands on it: the classes it calls, the callers of what it changed, and the nearest feature that does the same job. Ask three things:
    - **Why did the change have to be this shape?** If it works around something, such as a type that says too little, a fact with two owners or a missing layer, name that earlier decision.
    - **Would the change be smaller, or not needed, if that decision were fixed?** Say which fix, and how big it is.
    - **Does the change repeat or contradict what the code around it already does?**
    Keep these findings apart from the findings on the change. Mark each one "outside this change", and say whether the fix is small enough to make here or is its own pull request. The lead decides. Do not ask the author to rebuild the app in one pull request.
25. **Open the report with the plain picture.** From fact 5. First the one decision the code makes. Then a table of the cases. Then where each piece lives. The findings come next. Function names and rule ids come last.

**Good**

```text
The change decides what the order page offers after a payment fails.

| Payment       | The page offers |
|---------------|-----------------|
| Card declined | Try again       |
| Card expired  | Change card     |
| Bank offline  | Try again later |

Against the ticket (1): an expired card gets "Try again", and the ticket
asks for "Change card". Fix: add the case in the use case, with a test.
Free (3): one branch no screen reaches, one comment the change made
false, 40 lines that go with all tests green on 3f9c2e1.
Scope (1): a banner on the orders list that the ticket does not ask for.
Outside this change (1): the page maps three failure codes itself because the
repository returns the raw code. Mapped once in the repository, this change
loses 30 lines. Its own pull request.
```

**Bad**

```text
15 findings: 2 major, 5 minor, 8 nits. See the comments on the pull request.
```

The bad one makes the reader open fifteen comments to learn what the change does, and tells them that thirteen may be skipped.
