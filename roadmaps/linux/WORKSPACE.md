# The Linux Workspace

How to organize the machines, notes, scripts, modules and projects you produce while walking the linux roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/linux/workspace ~/src/linux-hunter
```

```bash
cd ~/src/linux-hunter && git init && export ROADMAPS=~/src/roadmaps
```

```bash
./q new e lab-vm-install
```

In a PowerShell 7 session, run `./q.ps1` wherever this guide says `./q`: the same commands on the same files. The quests themselves still run on Linux, so `play`, `run`, `vm` and `kernel` need a Linux machine or WSL2. Point it at the briefs with `$env:ROADMAPS = "$HOME/src/roadmaps"`.

## Why one workspace

The roadmap stacks: the report script of E-Rank becomes the toolkit of C-Rank and the fleet tool of A-Rank; the hello module grows into a misc device, a PCI driver and finally a driver for a device you designed; the lab VM becomes a fleet rebuilt by one command. If every quest starts from an empty directory and a hand configured VM, you repeat the same setup a hundred times and lose the notes that explain why things work. One git repository with a lab you can recreate keeps all of it in reach.

## Layout

```
linux-hunter/
├── q                       helper for the playground cycle, lab VMs and test kernels
├── q.ps1                   the same helper for PowerShell
├── lab/                    lab.sh (QEMU plus cloud-init), user-data.yaml; images/ and vms/ are ignored
├── toolkit/                your admin scripts, promoted from quests, with bats tests in tests/
├── ansible/                inventory, site.yml and roles/: the lab as code
├── kernel/fragments/       Kconfig fragments for lab kernels (debug, tracing, your own options)
├── runbooks/               one Markdown runbook per failure you have fixed twice
├── playground/             the quest you are on right now (ignored by git)
├── quests/<rank>/<id>/     every cleared quest: NOTES.md plus its scripts, units, configs or code
├── projects/<id>/          dungeons, raids and bosses that outgrow a folder
└── templates/              NOTES.md and starters for sh, c, module and bpf quests
```

Kernel trees are large and have their own history. Keep them outside the workspace (`~/src/linux`, set `KSRC` if it lives elsewhere) and keep only your config fragments, patches you send (`git format-patch` output) and notes here.

## The playground cycle

1. `./q new <rank> <id> [sh|c|module|bpf|none]` fills the playground with `NOTES.md` (the brief is included if `ROADMAPS` points to this repository) and a starter: `run.sh` for admin quests, a C program, an out of tree module with its `Kbuild`, or a bpftrace script.
2. Work and run with `./q play`. It runs `make` when there is a Makefile (modules build against `KSRC` or the running kernel's headers) and then `run.sh`.
3. Write what you ran and learned in `NOTES.md` as you go: the commands that mattered, the output that surprised you, and how to undo it. These notes are the real product of admin quests.
4. When the quest is cleared, `./q save` cleans build output, archives the folder to `quests/<rank>/<id>/`, empties the playground and prints the commit command.
5. `./q load <rank>/<id>` brings an old quest back when a later brief says "grow your ...", and `./q run <rank>/<id>` reruns it untouched.

Nothing is ever lost: before `new` or `load` overwrites a playground that was not saved, it is copied into `.stash/`.

## The lab

- **Never experiment on your host.** Every quest that changes a system, loads a module, crashes a kernel or attacks something runs in a lab VM. `./q vm up lab1` creates one from a cloud image in `lab/images/`, with an SSH port on 127.0.0.1; `./q vm ssh lab1` logs in.
- **Snapshots before surgery.** Overlays make VMs cheap: `./q vm rm lab1 && ./q vm up lab1` gives you a fresh machine in a minute. Use libvirt or Proxmox later when quests ask for them.
- **Rebuild, do not repair, the lab.** From D-Rank on, `ansible/site.yml` should be able to rebuild every lab VM. If you configured something by hand, it belongs in a role before the quest is saved.
- **Kernel work stays in QEMU.** `./q kernel build` and `./q kernel boot` run your tree with virtme-ng when it is installed (plain QEMU otherwise). Start from a distribution config plus `kernel/fragments/lab.config`, which enables debug info, BTF, ftrace, kprobes, lockdep and kmemleak.

## Rules that keep the workspace healthy

- **Rule of two.** The second time you write the same script or function, move it into `toolkit/` with a bats test. Archived quests shrink to what is new about them.
- **Every change has an undo.** A quest is not cleared until its notes say how to revert what it did.
- **Secrets never enter the workspace.** Keys stay in `~/.ssh`, vaults or systemd credentials; `.gitignore` already drops images, VM disks and kernel build output.
- **Big things get a project.** Dungeons, raids and bosses get `./q project <id>`, with their own README, code and tests. Promote reusable parts back into `toolkit/`, `ansible/roles/` or `kernel/fragments/`.
- **Patches are artifacts.** When a quest sends a patch upstream, keep the `format-patch` files and the review thread link in the quest folder.
- **`./q test` stays green.** It runs ShellCheck on every script and the toolkit's bats tests when the tools are installed.
- **One commit per cleared quest.** The message names the quest (`Clear quest linux/first-service`). Your git log becomes your quest history.
- **Tick the box.** After each commit, check the quest in your hunter log and run `python3 system.py status linux`.

## Streaming tips

- A tmux layout with the VM console, a shell and `journalctl -f` shows viewers everything a change does.
- Kernel panics are good content: boot test kernels with `-no-reboot` so the oops stays on screen.
- Never stream a terminal that shows real hosts, keys or internal addresses; the lab uses 127.0.0.1 forwards and throwaway keys for a reason.
- `python3 system.py status linux` makes a good end of stream screen.
