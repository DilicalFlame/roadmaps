# Projects

One folder per long lived program, created by the quest that starts it: `gmath`, `pixels`, `imagekit` and a three.js sandbox at E-Rank, `tracer`, `shaderlab` and your mini engine at D-Rank, `rhi`, `meshkit`, `vecdraw`, `animkit`, `physkit`, `gpuprims`, `webgfx` and `cook` at C-Rank, and so on. Give each its own `CMakeLists.txt`, `package.json` or `pyproject.toml` with tests, so the top level `make test` finds it.

Shared C++ code is consumed through CMake targets (`gmath::gmath`, `imagekit::imagekit`), never by copying files between projects.
