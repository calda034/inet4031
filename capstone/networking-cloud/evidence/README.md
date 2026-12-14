# Evidence

Read these in number order. Phase 3 is not a capture. It is the controls file next to this folder, CONTROLS.md.

1. Environment. Checkpoint before any scale change. `1-environment/environment-checkpoint.txt`
2. Baseline. 3 users, 1 minute. 3.0 requests/s, p95 13 ms, 0 failed. `2-baseline/baseline.txt`
4. Snapshot. One run of collect-evidence.sh. `4-snapshot/collected-20261214T025523Z.txt`
5. Scale and drill. Read the files in `5-scale/` from 01 to 06: memory budget, the HPA trace from 2 pods to 3, the disruption budget at 2 pods and at 3, the note on what that budget does not cover, then the 6 minute drill.
6. Network. db-clients removed, then put back. `6-network/netpol-before-after.txt`
