# Run the tests of every project. Each project folder owns its own build:
# Python projects have a pyproject.toml, C++ projects a CMakeLists.txt,
# Rust projects a Cargo.toml. This file only walks them.

PY_PROJECTS   := $(patsubst %/pyproject.toml,%,$(wildcard projects/*/pyproject.toml))
CPP_PROJECTS  := $(patsubst %/CMakeLists.txt,%,$(wildcard projects/*/CMakeLists.txt))
RUST_PROJECTS := $(patsubst %/Cargo.toml,%,$(wildcard projects/*/Cargo.toml))

.PHONY: test test-py test-cpp test-rust clean

test: test-py test-cpp test-rust

test-py:
	@for p in $(PY_PROJECTS); do echo "== $$p"; (cd $$p && python -m pytest -q) || exit 1; done

test-cpp:
	@for p in $(CPP_PROJECTS); do echo "== $$p"; \
	  cmake -S $$p -B $$p/build -DCMAKE_BUILD_TYPE=Release >/dev/null && \
	  cmake --build $$p/build -j && ctest --test-dir $$p/build --output-on-failure || exit 1; done

test-rust:
	@for p in $(RUST_PROJECTS); do echo "== $$p"; (cd $$p && cargo test --quiet) || exit 1; done

clean:
	@for p in $(CPP_PROJECTS); do rm -rf $$p/build; done
	@for p in $(RUST_PROJECTS); do (cd $$p && cargo clean); done
