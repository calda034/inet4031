# Evidence

The folder numbers are the order. There is no folder 3. That part is CONTROLS.md, one level up.

1-environment is the checkpoint, back when web and the database were still one pod each.
2-baseline is the week 10 smoke test. 3 users, 1 minute, 180 requests, about 3.0 a second, p95 13 ms, none failed.
4-snapshot is the one time I ran collect-evidence.sh.
5-scale is the week 12 work. Inside it, 01 is the memory math, 02 is the HPA going from 2 pods to 3, 03 and 04 are the disruption budget at 2 pods and then at 3, 05 is what that budget does not stop, and 06 is the 6 minute drill.
6-network is db-clients taken off, then put back. Once it was back, the extra pod was refused. Web still connected.
