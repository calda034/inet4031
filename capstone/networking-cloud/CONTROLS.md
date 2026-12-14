# Controls and risks

Harborlight expects the status page to take about 3 times the traffic we measured, once the new depot starts filing incidents. The baseline was 3.0 requests/s. Today there is 1 web pod and 1 database pod. If the web pod dies, the page is down until a new one starts. The database stays at 1 pod. Extra memory beyond today has to stay under 768Mi.

## Controls

In place now:

1. Web and db are created from the OpenTofu files in week-5, not from commands typed by hand.
2. deploy.sh runs every 2 minutes. It deploys only after the GitHub check has passed.
3. The database password and the Flask secret are in the secret app-secrets. The configmap only has the database name and user.
4. The web pod runs as user 10001. Privilege escalation is off, and all capabilities are dropped.
5. Web requests and limits are 50m/500m CPU and 64Mi/256Mi memory.
6. Db requests and limits are 100m/500m CPU and 128Mi/512Mi memory.
7. Web is not Ready until a check to http://localhost:5000 succeeds.
8. Db is not Ready until pg_isready succeeds.
9. NetworkPolicy db-clients allows only pods labeled app=web and app=db-exporter to reach the database on TCP 5432.
10. db-exporter is running, so Prometheus can see the database.
11. week-9/backup.sh runs every 5 minutes.

In place since Week 12:

12. The database stays at 1 replica. It is not autoscaled.
13. HPA web is in place. Minimum 2, maximum 3, CPU target 30 percent of the 50m request. A surge of 1 during a rollout can reach 4 pods, which is 3 past the original 1. 3 x 256Mi = 768Mi.
14. PodDisruptionBudget web is in place, minAvailable 1. It limits a drain. It does not stop a pod delete, and this VM has only one node.
15. Web rolling update is maxSurge 1 and maxUnavailable 0, so one ready pod can stay up during an image change.

## Risks

| Risk | Before | After the change |
| --- | --- | --- |
| The only web pod dies or a rollout replaces it | Impact high. Likelihood high while there is 1 replica. The page errors until the new pod is Ready. | HPA can raise the count under load, and the rollout should keep one pod Ready. Impact drops to medium for a single pod. A dead node still takes the whole VM, so that outage stays high. |
| Traffic goes to about 3x (9 requests/s) and nothing adds pods | Impact high. Likelihood high once the depot is live. The one pod just gets busier. | The HPA adds web pods from CPU. Impact medium. Scale-up is not instant, so a short slow period is still likely. |
| The one database pod is lost | Impact high. Likelihood medium. | We are not adding a second database. Backups every 5 minutes limit how much new data is lost. The page still stops until restore. Impact stays high. |
| A pod other than web connects to the database | Impact high. Likelihood low. db-clients is already on. | The test is in evidence/6-network/netpol-before-after.txt. With the policy off, a pod that is not web opened the database port. With db-clients back, that pod was refused and a web pod still connected. Likelihood stays low while that policy stays on. |
| Extra web pods use more than 768Mi | Impact medium. The node is already at 42% memory. Likelihood medium if maxReplicas is left open. | Cap maxReplicas so the extra web memory stays at or under 768Mi. Likelihood low if that cap is kept. |

