# INET4031

Santiago Caldas Quiroga, INET 4031 (001), Fall 2026.

This is the semester repo for the systems course. Each week gets its own folder. The remote is [calda034/inet4031](https://github.com/calda034/inet4031).

## Capstone

The final project is here. Track: Networking and Cloud. The app is the Harborlight status page on one local k3s node. Web adds pods when traffic is about 3 times the baseline. The database stays at one pod.

The weekly labs are `week-3` through `week-10`. The capstone folder is the one to open for the final:

- `capstone/networking-cloud/ARCHITECTURE.md` is the request path
- `capstone/networking-cloud/RUNBOOK.md` is how to check it and recover it
- `capstone/networking-cloud/CONTROLS.md` is the 15 controls and the risk register
- `capstone/networking-cloud/evidence/README.md` is the order of the saved output
- `docs/qa-report-final.md` is the test results

Start here: https://github.com/calda034/inet4031/tree/main/capstone/networking-cloud

The saved demo output is in the `evidence` folder inside that link. How to run it is the section at the bottom of this file.

## week-3

`week-3/app` is the Flask incident tracker, built and run as the `incident-tracker` image. The real key stays in `week-3/app/.env` and is not committed. Copy `.env.example` and fill that in locally before starting the container.

## Reach the week-3 app

Inside the VM: http://127.0.0.1:8080

From the Mac: http://192.168.64.10:8080

`localhost:8080` on the Mac reaches the Mac, not the VM. If the Mac address stops working, run `hostname -I` in the VM and use the `192.168.64.x` address with port `8080`.


## How to run this

The capstone work is the Harborlight status page on one k3s node. Web scales. The database stays at one pod. The written path is capstone/networking-cloud/ARCHITECTURE.md. Day to day checks are in capstone/networking-cloud/RUNBOOK.md.

The machine this was built on is a UTM VM, Ubuntu 26.04.1, 2 CPUs, 3.3Gi RAM, about 37G disk. The node name is calda. From the Mac the address has been 192.168.64.10. VirtualBox is not what this cluster runs on.

### On this VM

```
export KUBECONFIG=$HOME/.kube/config
cd ~/inet4031
git checkout main
git pull --ff-only
kubectl get nodes,pods,hpa,pdb,networkpolicy
curl -s -o /dev/null -w "%{http_code}\n" http://$(kubectl get service web -o jsonpath='{.spec.clusterIP}'):8080/health
```

200, one Ready node, HPA web, PDB web, and NetworkPolicy db-clients is the check. k6 for a short run is ./week-10/run-k6.sh. The 9 requests/s script is capstone/networking-cloud/k6/scale.js. Point BASE_URL at the web Service, not at a port-forward.

### On a new VM

Weeks 7, 8, and 9 already have rebuild notes. This is the order, including the parts that are not in git.

1. Install git, Docker, k3s, OpenTofu, Helm, jq, and k6. Copy the k3s kubeconfig to ~/.kube/config and export KUBECONFIG=$HOME/.kube/config. Run gh auth login. Set git user.name and user.email.
2. Ubuntu 26.04 can block the Postgres entrypoint. Before the first apply:

```
echo kernel.apparmor_restrict_unprivileged_unconfined=0 | sudo tee /etc/sysctl.d/90-k3s-apparmor.conf
sudo sysctl --system
```

3. Clone this repo and stay on main. Copy week-5/terraform.tfvars.example to week-5/terraform.tfvars and fill in the database user, password, database name, and Flask secret. Do not commit that file.
4. Build the web image and import it under the tag week-5/web.tf names. Right now that tag is v3.

```
docker build -t docker.io/library/week-4-web:v3 week-4/app
docker save docker.io/library/week-4-web:v3 | sudo k3s ctr images import -
```

5. From the repo root, run ./week-7/deploy.sh. The first run on a new VM deploys the current main. It applies week-5, including the HPA, the disruption budget, and db-clients, and it installs Prometheus from week-6.
6. Put the two cron lines back, from the repo root:

```
( crontab -l 2>/dev/null; echo "*/2 * * * * $PWD/week-7/deploy.sh >> $HOME/deploy.log 2>&1" ) | crontab -
mkdir -m 700 ~/backups
( crontab -l 2>/dev/null; echo "*/5 * * * * $PWD/week-9/backup.sh >> $HOME/backup.log 2>&1" ) | crontab -
```

7. Proof of life: one node Ready, HPA web and PDB web exist, /health on the web Service returns 200, and a 60 second k6 run finishes. ./week-10/run-k6.sh is that short run.

A second VM was not built in Week 13. The gap log is capstone/networking-cloud/REBUILD-GAPS.md. Keep this VM until that second one actually comes up.
