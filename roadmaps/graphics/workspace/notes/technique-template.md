# Technique notes template

Copy this file per technique or paper you implement (for example `notes/cascaded-shadows.md`).

Source: <paper, talk or book, section, link>
Reference implementation: <engine or sample and version, or none>

## What it promises

| Claim | Conditions |
|-------|------------|
| soft shadows with stable edges | directional light, four cascades |

## What I measured

| Scene | GPU and resolution | Time (ms) | Image difference vs reference | Capture |
|-------|--------------------|-----------|-------------------------------|---------|
| | | | | `captures/...` |

## Details the source leaves out

| Detail | Source says | Reference code does | I chose |
|--------|-------------|---------------------|---------|
| depth bias | nothing | slope scaled, 1.5 | same, tuned per cascade |

## Where it breaks

Scenes, camera moves or hardware where the technique fails, with screenshots.
