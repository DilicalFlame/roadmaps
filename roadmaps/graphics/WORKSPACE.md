# The Graphics Hunter Workspace

How to organize the code, scenes, captures and reports you produce while walking this roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/graphics/workspace ~/src/graphics-hunter
```

```bash
cd ~/src/graphics-hunter && git init && make test
```

Without GNU make (on Windows, for example), `./make.ps1 test` in PowerShell 7 runs the same targets.

## Why one workspace

Graphics programs feed each other: `gmath` is used by every renderer, `imagekit` loads and compares every image, `pixels` is the CPU reference for your GPU renderers, `tracer` is the ground truth for your real-time lighting, `meshkit` and `cook` prepare the assets that `forge` streams, and `rhi` runs all of them on OpenGL, Vulkan, Direct3D 12, Metal and WebGPU. Keeping them in one repository means a B-Rank render graph can use your C-Rank shader library and your D-Rank image tests without copying code, and every number in a report can be traced to a commit.

## The one rule

An image is a claim, so prove it. Every renderer is compared with a reference (a hand computed value, your CPU version, a reference renderer or a published scene) and the difference is measured. Every speed claim names the GPU, the driver, the resolution and the capture it came from.

## Layout

```
graphics-hunter/
├── Makefile              runs the tests of every project, C++, web and Python
├── make.ps1              the same targets for PowerShell, without make
├── projects/             one folder per long lived program, each with its own build
│   ├── gmath/  pixels/  imagekit/  tracer/  shaderlab/  webgfx/  rhi/
│   └── forge/  meshkit/  vecdraw/  animkit/  physkit/  gpuprims/  cook/  ...
├── scenes/               small test scenes with reference images (in git)
│   └── external/         Sponza, Bistro, glTF samples, fetched by script (ignored)
├── captures/             RenderDoc, Nsight, PIX and Xcode captures (ignored)
├── runs/                 renders and benchmark outputs (ignored)
├── reports/              images, diffs, charts and write ups that prove each quest (in git)
└── notes/                technique notes, derivations and paper reproductions
```

## The render cycle

1. Write or extend the code in its project, with unit tests for the math and the CPU paths that run in seconds.
2. Add or pick a scene in `scenes/` with a reference image and a threshold.
3. Render it. Outputs go to `runs/<date>-<project>-<scene>/` with the commit, the GPU, the driver, the resolution and the timings.
4. Copy the images, the difference images and the timing table that answer the quest into `reports/<quest-id>/`, with a short README naming the run and the capture.
5. `make test` runs every project's tests. From C-Rank on, CI renders the test scenes and fails on image differences or performance regressions.

## Tests that graphics code needs

- **Unit tests** for math and geometry with tolerances, never `==` on floats.
- **Image tests** against references with a perceptual metric such as FLIP and a recorded threshold.
- **Statistical tests** for samplers and BSDFs: chi square tests of sampling against evaluation, white furnace tests for energy.
- **Validation** of every GPU API call: validation layers, the debug layer and synchronization validation on in debug builds.
- **Performance tests** on fixed camera paths with GPU timings per pass, compared against the noise of earlier runs.

## Captures and hardware

Keep a short `HARDWARE.md` in the workspace listing every GPU, driver and display you test on. Name captures by date, project, scene and GPU. Never commit captures, large renders or downloaded scenes; copy only the screenshots and numbers into `reports/`.

## Techniques and papers

For every technique or paper you implement, copy `notes/technique-template.md`: what it promises, what you measured, the details the source leaves out and where it breaks. These notes become the reproductions of A-Rank and the papers of N-Rank.
