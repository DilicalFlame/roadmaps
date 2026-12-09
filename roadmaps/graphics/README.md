# Computer Graphics: Pixels, Shaders, Engines and Light

From your first pixel and your first vector to the research frontier of rendering: the math from arithmetic to tensors, rasterizers and ray tracers written by hand, GLSL, HLSL, WGSL and Slang, Canvas, WebGL2, three.js and WebGPU, OpenGL, Vulkan, Direct3D 12 and Metal, raylib, SDL3 and Dear ImGui, real-time rendering, path tracing, GPU architecture and CUDA, geometry processing, animation, physics and VFX, procedural content, color and displays, your own engine, Godot, Unity and Unreal, performance, neural and differentiable graphics, XR, and production pipelines with glTF and USD. C++ is the main language, with TypeScript in the browser to start and Python for tools and neural graphics.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the twenty four skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | the briefing chapter: the image as a claim rule, languages, equipment, library and the programs that grow |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your projects, test scenes, captures and reports |
| [workspace/](workspace) | a ready to copy workspace template |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess graphics
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
