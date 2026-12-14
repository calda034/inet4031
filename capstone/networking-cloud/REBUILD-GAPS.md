# Rebuild Gap Log

Rebuild date: 2026-12-14
VM: not created. The working cluster is the UTM VM named Linux 2. VirtualBox is not installed on the Mac.
Started from commit: 70b3708

| # | Step in README | What happened | Root cause | Fix (PR link) |
| --- | --- | --- | --- | --- |
| 1 | Create a new VirtualBox VM and clone the repo | The step did not start | VirtualBox.app is not on the Mac, so there is no VBoxManage. The semester VM is UTM. | The README now says this cluster is the UTM VM and lists the CPU, memory, and disk it reported. A second VM is still not built. |
| 2 | First database start | Not retested on a new VM. On this VM the Postgres pod stayed unready until a sysctl change. | Ubuntu 26.04 sets kernel.apparmor_restrict_unprivileged_unconfined=1, and the official image hangs in gosu. The setting was only in /etc. | The How to run section now has the sysctl file and sudo sysctl --system before the first deploy. |
| 3 | First web deploy | Would fail on a new VM if k3s does not already have week-4-web:v3 | v3 is a local tag. It is not pulled from a registry. | The README now builds week-4/app and imports that tag before deploy.sh. |

## What we would do differently

I would write the AppArmor line into the Week 4 notes when the database first failed, not in Week 13. I would also decide in Week 11 that the second machine has to be UTM, since that is the program that actually runs this VM, and try one clone before the last week.
