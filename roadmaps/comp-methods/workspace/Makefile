# Run the tests of every project. Each project folder owns its own build:
# Python projects have a pyproject.toml, C++ projects a CMakeLists.txt,
# Julia projects a Project.toml. This file only walks them.

PY_PROJECTS    := $(patsubst %/pyproject.toml,%,$(wildcard projects/*/pyproject.toml))
CPP_PROJECTS   := $(patsubst %/CMakeLists.txt,%,$(wildcard projects/*/CMakeLists.txt))
JULIA_PROJECTS := $(patsubst %/Project.toml,%,$(wildcard projects/*/Project.toml))

.PHONY: test test-py test-cpp test-julia clean

test: test-py test-cpp test-julia

test-py:
	@for p in $(PY_PROJECTS); do echo "== $$p"; (cd $$p && python -m pytest -q) || exit 1; done

test-cpp:
	@for p in $(CPP_PROJECTS); do echo "== $$p"; \
	  cmake -S $$p -B $$p/build -DCMAKE_BUILD_TYPE=Release >/dev/null && \
	  cmake --build $$p/build -j && ctest --test-dir $$p/build --output-on-failure || exit 1; done

test-julia:
	@for p in $(JULIA_PROJECTS); do echo "== $$p"; \
	  julia --project=$$p -e 'using Pkg; Pkg.instantiate(); Pkg.test()' || exit 1; done

clean:
	@for p in $(CPP_PROJECTS); do rm -rf $$p/build; done
