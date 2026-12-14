# Runbook

How to check the status page, the scaler, and how to get a bad web deploy back. Commands assume the repo is at ~/inet4031 and KUBECONFIG is $HOME/.kube/config.

## See the page

From the VM, against the Service, which spreads across every web pod:

```
curl -s -o /dev/null -w "%{http_code}\n" http://$(kubectl get service web -o jsonpath='{.spec.clusterIP}'):8080/health
```

A browser on the VM:

```
kubectl port-forward --address 127.0.0.1 service/web 8080:8080
```

Then open http://127.0.0.1:8080. Do not start a second forward if something already has that port.

## Is it healthy

```
kubectl get nodes
kubectl get pods
kubectl get hpa web
kubectl get pdb web
kubectl get networkpolicy db-clients
kubectl top pods
```

Web should be at least 2 pods. The database stays at 1. HPA max is 3. If the HPA target shows unknown, the metrics server is not answering and nothing will scale.

## Load

Baseline, about 3 requests/s for 1 minute:

```
./week-10/run-k6.sh
```

Three times that rate, 9 requests/s for 5 minutes:

```
BASE_URL=http://$(kubectl get service web -o jsonpath='{.spec.clusterIP}'):8080 \
  k6 run capstone/networking-cloud/k6/scale.js
```

Watch the replica count in another terminal:

```
kubectl get hpa web -w
```

Scale-up is not instant. Scale-down waits several minutes. The database is not part of this test.

## A pod dies

Delete one web pod only. Do not delete the db pod. Do not stop the node.

```
kubectl delete pod -l app=web --field-selector=status.phase=Running --wait=false
```

That command can match more than one pod. To delete a single one, pass the pod name from kubectl get pods -l app=web. A replacement should become Ready, and the Service should keep the other web pods. The disruption budget does not block this delete.

## A new image

Build a new tag. Do not overwrite v2 or v3 while they are in use. Import it into k3s before the pull request that names it.

```
docker build -t week-4-web:vN week-4/app
docker save week-4-web:vN | sudo k3s ctr images import -
```

Change the image line in week-5/web.tf, open a pull request, and let deploy.sh apply it after the gate is green. A hand edit on the cluster is undone by the next deploy.

## Deploy and roll back

```
crontab -l
tail -n 20 ~/deploy.log
./week-7/deploy.sh
```

deploy.sh skips the run if this folder is not on main, or if tracked files are dirty. To undo a merge:

```
git revert -m 1 <merge-commit>
```

Open a pull request with that revert and merge it. The cron deploys origin/main after the gate passes.

If the database pod stays at 0/1 on a new Ubuntu install, check the AppArmor sysctl in the README. Do not set runAsUser 999 on the database.

## Backups

```
ls -1t ~/backups | head
./week-9/restore.sh ~/backups/<file>
```

The backup cron is every 5 minutes. A restore puts that dump into the database that is already running.

## After the network test

If db-clients is missing, the next successful deploy.sh puts it back from week-5/network.tf. Until then, any pod can open the database port. Do not leave the debug pod running. Its name was dns-debug.
