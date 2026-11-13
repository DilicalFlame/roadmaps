# Rules of engagement

- In scope: only systems I own and run (this lab's containers, my VMs, my
  hardware, my accounts).
- Out of scope: everything else, always.
- Targets run on the internal Docker network (no route out) or on host-only VMs.
- Reset: `just down && just up` rebuilds the lab; VM snapshots reset the VM quests.
- Every attack ends in a fix and a regression test in `lab/attacks/`.
