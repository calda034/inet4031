# Notes for the 5 minute recording

Record the screen on the UTM VM. Read these beats. The numbers are the ones already in evidence/.

1. Baseline. Week 10 smoke test, 3 users, 1 minute, web Service 10.43.223.66:8080. 3.0 requests/s, p95 13 ms, nothing failed. One web pod at that time.
2. What changed. HPA web, min 2 max 3, CPU target 30 percent. Disruption budget minAvailable 1. Rolling update keeps a pod up. Database still one pod. Extra web memory at the busy moment is 3 x 256Mi = 768Mi.
3. Scale-up. k6 held 9 requests/s. Replicas went from 2 to 3. p95 8 ms, 0 failed. Show evidence/5-scale/02-hpa-over-time.txt.
4. Drill. Same 9 requests/s for 6 minutes. The deploy gate rolled the image from v2 to v3, and one web pod was deleted. 0.00 percent failed. Show evidence/5-scale/06-drill.txt. Say the budget does not stop a delete, and one node means a dead machine takes the database too.
5. Network. k6 hits Service web. The app uses the name db, which is Service db. db-clients allows web and the exporter on TCP 5432. With the policy off, a debug pod could open that port. With the policy back, that pod was refused and web still connected. Show evidence/6-network/netpol-before-after.txt.
6. Close. The second VM was not built. VirtualBox is not on the Mac. The README now has the sysctl and the image import so that step is written down.
