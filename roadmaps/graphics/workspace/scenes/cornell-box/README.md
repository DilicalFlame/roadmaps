# Cornell box

Build this scene from the published Cornell box measurements: five walls, two boxes and a ceiling light, with the measured reflectances converted to RGB or kept as spectra.

- `scene.*`: the scene in your own format, glTF or a pbrt v4 subset
- `reference.exr`: a converged render from an independent renderer, with its sample count and settings
- `README.md`: units, camera, how the reference was made

Image tests compare your renderers against `reference.exr` with FLIP or mean squared error and fail above a threshold you record here.

| Renderer | Metric | Threshold | Last result |
|----------|--------|-----------|-------------|
| tracer | FLIP mean | 0.02 | |
