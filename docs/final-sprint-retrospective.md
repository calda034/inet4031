# Individual Reflection

Looking back at the sprint, the part that held up was treating each week as its own change. The checkpoint and the baseline went in first. The scaler, the budget, and the image tag each had their own pull request after that. When the 9 requests/s run sat on 2 pods, the HPA was not broken. The CPU target was 50 percent, and the pods were already near that, so I lowered it to 30 percent and the count went to 3.

The deploy gate caught the OpenTofu format and the scan, which is what I wanted, but it also meant a docs change still has to wait on those jobs. The database outage at the start was not a bad manifest. Ubuntu 26.04 was blocking the Postgres entrypoint until the AppArmor sysctl was set. That line lives on the VM. I put it in the README so the next install does not depend on me remembering it.

I did not build the second VM. VirtualBox is not installed on the Mac, and this cluster is the UTM one. The gap log says that. The recording still has to be made from this machine. What I would repeat is the habit of saving the command output in evidence/ before writing the sentence about it.
