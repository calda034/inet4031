# Networking and Cloud

Harborlight status page on one local k3s node. Web adds pods when traffic is about 3 times the baseline. The database stays at one pod.

Read these in order:

1. `NOTES.md` is the baseline, taken before any scale change.
2. `CONTROLS.md` is the 15 controls and the risk register.
3. `ARCHITECTURE.md` is the path from k6 to the database.
4. `RUNBOOK.md` is how to check the page and how to roll back.
5. `evidence/README.md` is the saved command output, in phase order.
6. `REBUILD-GAPS.md` is the rebuild log. A second VM was not built.

Also in this folder: `TOOL-VERSIONS.txt`, `collect-evidence.sh`, and the k6 scripts in `k6/`. The test results are `docs/qa-report-final.md`. The short reflection is `docs/final-sprint-retrospective.md`.
