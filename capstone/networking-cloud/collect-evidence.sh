#!/usr/bin/env bash
# Save a snapshot of the cluster. Run from anywhere:
#   ./capstone/networking-cloud/collect-evidence.sh
set -eu
export PATH="/usr/local/bin:/usr/bin:/bin:$PATH"
export KUBECONFIG="${KUBECONFIG:-$HOME/.kube/config}"

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
mkdir -p capstone/networking-cloud/evidence/4-snapshot
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="capstone/networking-cloud/evidence/4-snapshot/collected-${STAMP}.txt"

run() {
  echo
  echo "\$ $*"
  "$@"
}

{
  echo "Evidence snapshot ${STAMP}"
  echo "Repo: ${ROOT}"
  run date -u
  run kubectl get nodes -o wide
  run kubectl get deploy,svc,pods -o wide
  run kubectl get networkpolicy,hpa,pdb
  run kubectl top pods
  run kubectl top nodes
  IP="$(kubectl get service web -o jsonpath='{.spec.clusterIP}')"
  echo
  echo "\$ curl http://${IP}:8080/health"
  curl -s -o /dev/null -w "%{http_code}\n" --max-time 5 "http://${IP}:8080/health" || echo "health check failed"
  echo
  echo "\$ curl http://localhost:8080/health"
  curl -s -o /dev/null -w "%{http_code}\n" --max-time 5 "http://localhost:8080/health" || echo "localhost check failed"
  echo
  echo "\$ tail -5 ~/deploy.log"
  tail -5 "$HOME/deploy.log" || echo "no deploy.log"
} > "$OUT"

echo "Wrote $OUT"
