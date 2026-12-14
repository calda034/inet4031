# Networking and Cloud

The Harborlight status page, on one virtual machine. The web side can add more copies when traffic goes up. The database stays as one copy.

1. NOTES.md. What the page looked like before those changes.
2. CONTROLS.md. The checks, and the risks before and after.
3. ARCHITECTURE.md. How one visit gets from the test to the database.
4. RUNBOOK.md. How to check the page, and how to undo a bad update.
5. evidence/README.md. The saved output, in order.
6. REBUILD-GAPS.md. The second machine was not built. This file says why.

Tool versions and the evidence script are in this folder. The load tests are in k6/. The test table is docs/qa-report-final.md. The reflection is docs/final-sprint-retrospective.md.
