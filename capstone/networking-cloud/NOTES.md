# Week 11 notes

This is the baseline, taken before any scaling change. The test is the week 10 smoke test: 3 users for 1 minute, against the web Service at http://10.43.223.66:8080.

The run did 180 requests, about 3.0 per second. p95 was 13 ms. None failed. Pod use right after the run was web 23m CPU and 32Mi, db 20m and 40Mi, db-exporter 1m and 8Mi. The node was at 106m CPU (5%) and 1420Mi (42%).

How one request gets to the database:

1. k6 runs on the VM and calls the web Service, http://10.43.223.66:8080.
2. Service web, port 8080, sends it to the web pod at 10.42.0.91:5000. The app listens on 5000.
3. The app opens host name db on port 5432. That name is the db Service, 10.43.251.154:5432.
4. Service db sends it to the db pod at 10.42.0.90:5432.
5. NetworkPolicy db-clients lets pods labeled app=web, and the db-exporter, reach the database on TCP 5432. k6 only talks to web, so that policy is not on the k6 hop.

There is no Nginx on this VM. The raw numbers are in evidence/2-baseline/baseline.txt.
