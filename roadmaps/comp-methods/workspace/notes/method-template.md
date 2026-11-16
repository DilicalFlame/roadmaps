# Method notes template

Copy this file per method or paper you implement (for example `notes/gmres.md`).

Source: <paper or book, section, link>
Reference implementation: <library and version, or none>

## What the theory promises

| Quantity | Promised behavior | Conditions |
|----------|-------------------|------------|
| error in max norm | O(h^2) | smooth solution, uniform grid |

## What I measured

| Study | Observed order or rate | Expected | Run |
|-------|------------------------|----------|-----|
| | | | `runs/...` |

## Details the source leaves out

| Detail | Source says | Reference code does | I chose |
|--------|-------------|---------------------|---------|
| stopping tolerance | nothing | relative residual 1e-8 | same as code |

## Where it breaks
