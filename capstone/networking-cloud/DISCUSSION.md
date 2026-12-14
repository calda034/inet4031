# Discussion notes

Short answers from the measurements. These are for the course Google Doc if that is still where the five questions go.

1. Web CPU is the first limit I actually hit. At 9 requests/s the pods sat near half of the 50m request, and a 50 percent HPA target did not add a pod. Dropping the target to 30 percent took the count from 2 to 3. p95 stayed at 8 ms, so the page did not fall over. The database was not the thing that moved.

2. With a floor of 2, the user in that test did not see errors during the gap. The extra pod was already there, and the failed rate stayed 0. The cost is one web pod of 256Mi even when the depot is quiet. A floor of 1 would save that memory and would drop the page if the only pod died during a rollout.

3. I did not time the second the deleted pod left the Endpoints list. What I have is the k6 window. Across 6 minutes, including the image rollout and one web pod delete, http_req_failed was 0.00 percent. maxUnavailable is 0, and the readiness check is a request to localhost port 5000, so a pod that fails that check should leave the Service. The disruption budget did not delay the delete.

4. The database is one pod and one disk. A second web pod is just another copy of the same stateless container. A second database would need a decision about which one takes writes, or a copy of every write. We did not build that. The backup runs every 5 minutes, so a lost database pod can lose the incidents filed since the last dump, and the page stays down until a restore.

5. The cheapest setup that still kept the page up in these tests is minReplicas 2, maxReplicas 3, and no second database. The 9 requests/s run needed 3 web pods and stayed under 1 percent failed. The memory at the surge is 768Mi of web limit beyond the original one pod, which is the whole budget, so I would not add a fourth replica or a debug pod that stays up.
