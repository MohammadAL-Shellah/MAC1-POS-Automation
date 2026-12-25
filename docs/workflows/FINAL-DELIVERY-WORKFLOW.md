# Final Delivery Workflow

Read before saying that a story is finished and before sending its reports.

1. Stop testing. Update the state file and write down what is still open.
2. Run the dashboard sync. If it fails, solve this first, or write it as a limitation.
3. Read the Test Runs back from DevOps and fix missing attachments or comments.
4. Fill [FINAL-DELIVERY-CHECKLIST.md](../qa-agent/FINAL-DELIVERY-CHECKLIST.md), points 1 to 13 and 16 to 20.
5. Close what can be closed. For the rest write the reason, the risk and what is needed.
6. Decide the recommendation with section 2 of the checklist.
7. Build the two PDF reports and the Bug Drafts PDF ([STORY-REPORT-TEMPLATE.md](../qa-templates/STORY-REPORT-TEMPLATE.md)), then points 14 and 15.
8. Run section 3 of [EVIDENCE-QUALITY-GATE.md](../qa-agent/EVIDENCE-QUALITY-GATE.md).
9. If a number differs anywhere, correct the source and build again. Never correct only the PDF.
10. Send the three PDF files to the user with a short summary: result, recommendation, open drafts and questions, unverified items, what the user has to decide.
11. Update the state file: delivered on <date>, next action.

A story with open important points can be reported, but only as Partially Verified, Blocked, Needs Clarification or Failed, never as Passed.
