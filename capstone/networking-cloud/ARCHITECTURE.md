# How a request gets to the database

This is the same path as the Week 11 note, written down after the scale-up. There is no Nginx on this VM. k6 runs on the VM and talks to the web Service. The web app then opens the name db.

Checked on 2026-12-14, while three web pods were up.

| Hop | Object | How I found it |
| --- | --- | --- |
| k6 on the VM | http://10.43.223.66:8080 | capstone/networking-cloud/k6/scale.js, BASE_URL set to the web Service |
| kube-proxy on node calda | Service web, ClusterIP 10.43.223.66, port 8080 | kubectl get svc web. The Service has no external IP, so the VM reaches that address on the node. |
| web endpoints | 10.42.0.94:5000, 10.42.0.95:5000, 10.42.0.96:5000 | kubectl get endpoints web. The app listens on 5000. These pod addresses change after a rollout. |
| a web pod | Deployment web, image week-4-web:v3 | kubectl get pods -l app=web |
| DNS name | db | The app connects to db:5432 (week-4/app/app.py). From inside a pod, that name resolved to 10.43.251.154. |
| db Service | db, ClusterIP 10.43.251.154, port 5432 | kubectl get svc db |
| db endpoint | 10.42.0.90:5432 | kubectl get endpoints db |
| db pod | db-68dc786d-hh676 | kubectl get pods -l app=db |
| NetworkPolicy | db-clients | kubectl get networkpolicy. It selects app=db and allows TCP 5432 from app=web and app=db-exporter. |

k6 is a program on the VM, not a pod, and it never opens port 5432. db-clients does not sit on the k6 hop. A port-forward to Service web also lands on web, not on the database, so it is not a test of this policy. The allow and deny test was done from pods. The output is evidence/6-network/netpol-before-after.txt.

```mermaid
flowchart LR
  k6[k6 on the VM] --> webSvc[Service web]
  webSvc --> webPod[web pod port 5000]
  webPod --> dbDns[DNS name db]
  dbDns --> dbSvc[Service db]
  dbSvc --> dbPod[db pod port 5432]
  policy[NetworkPolicy db-clients]
  policy -.-> dbPod
```

## What changed and why

The baseline was 1 web pod at about 3.0 requests/s. The depot case is about 3 times that, 9 requests/s.

- HPA web, minimum 2, maximum 3, CPU target 30 percent of the 50m request. At a 50 percent target the same 9 requests/s run stayed at 2 pods. At 30 percent it went from 2 to 3. The trace is evidence/5-scale/02-hpa-over-time.txt.
- PodDisruptionBudget web, minAvailable 1. It limits a drain. It does not stop kubectl delete pod. This VM has one node, so a drain would take web and the database down together. evidence/5-scale/05-pdb.txt says that.
- Rolling update maxSurge 1 and maxUnavailable 0, so a new web pod can become Ready before an old one is taken away.
- lifecycle ignore_changes on the web replica count, so the next deploy does not put the count back to the number in the file.
- Image tag v3, same build as v2, imported into k3s before the pull request. The drill rolled v2 to v3 through the deploy gate and deleted one web pod. k6 stayed at 9 requests/s for 6 minutes with 0.00 percent failed. evidence/5-scale/06-drill.txt.
- The database is still 1 pod. It was not scaled.

Memory: the baseline web pod limit is 256Mi. Maximum 3 replicas, plus one extra pod during the surge, is 4 pods, which is 3 past the baseline. 3 x 256Mi = 768Mi. The debug pod used for the network test had a 64Mi limit and was deleted. evidence/5-scale/01-memory-budget.txt.

## The policy test

db-clients was already in week-5/network.tf. For the before and after, I deleted it, tried both clients, applied it again, and tried both clients again.

Before, with the policy gone, a pod labeled app=dns-debug opened TCP to db port 5432, and a web pod did too.

After, with db-clients back, the debug pod got connection refused. The web pod still opened TCP. On this cluster the deny showed up as connection refused, not as a long hang.

The debug pod was deleted. db-clients is the policy that is on the cluster now.
