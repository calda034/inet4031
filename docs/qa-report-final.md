# QA report

Cases written against the local VM criteria, then run on the cluster that is already up. The database was not scaled in any of them.

| Case | What I expected | Result |
| --- | --- | --- |
| Baseline before the scaler | About 3 requests/s, p95 under 500 ms, 0 failed, 1 web pod | Pass. evidence/2-baseline/baseline.txt. 180 requests, 3.0 per second, p95 13 ms, 0 failed. |
| 3x load adds a web pod | 9 requests/s moves the HPA from its floor to at least one more pod, and http_req_failed stays under 1 percent | Pass. evidence/5-scale/02-hpa-over-time.txt. Replicas went from 2 to 3. p95 8 ms, 0 failed. A first try at a 50 percent CPU target did not add that pod. The target in week-5 is 30 percent. |
| Pod delete and image rollout | For at least 3 minutes, k6 to the web Service stays under 1 percent failed while one web pod is deleted and a new tag rolls through deploy.sh | Pass. evidence/5-scale/06-drill.txt. 6 minutes, 9.0 requests/s, p95 9 ms, 0.00 percent failed, 3241 requests. The gate rolled v2 to v3. One web pod was deleted in that window. |
| Disruption budget | get and describe at 2 pods and at 3, plus what it does not cover on one node | Pass. evidence/5-scale/03-pdb-before.txt, evidence/5-scale/04-pdb-scaled.txt, evidence/5-scale/05-pdb.txt. minAvailable is 1. A delete is not blocked by it. |
| Request path and db-clients | The path names the web Service, the name db, the db Service, and db-clients. One client is allowed and one is denied, before the policy and after it. | Pass. ARCHITECTURE.md and evidence/6-network/netpol-before-after.txt. With the policy removed, both clients opened TCP. With it back, app=dns-debug got connection refused and app=web still opened TCP. |
| Memory cap | Extra web memory at the busy moment stays at or under 768Mi, and maxReplicas is capped. db stays at 1. | Pass. evidence/5-scale/01-memory-budget.txt. maxReplicas 3. 3 extra pods x 256Mi = 768Mi. |
| Health on the Service | /health returns 200 | Pass on 2026-12-14. curl to the web Service /health returned 200. |

Not run: the proof of life on a second VM. That is the rebuild gap, not a pass.
