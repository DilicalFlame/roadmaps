# Run the tests of every project. Each project folder owns its own build:
# C++ projects have a CMakeLists.txt, web projects a package.json, Python
# projects a pyproject.toml. This file only walks them.

CPP_PROJECTS := $(patsubst %/CMakeLists.txt,%,$(wildcard projects/*/CMakeLists.txt))
WEB_PROJECTS := $(patsubst %/package.json,%,$(wildcard projects/*/package.json))
PY_PROJECTS  := $(patsubst %/pyproject.toml,%,$(wildcard projects/*/pyproject.toml))

.PHONY: test test-cpp test-web test-py clean

test: test-cpp test-web test-py

test-cpp:
	@for p in $(CPP_PROJECTS); do echo "== $$p"; \
	  cmake -S $$p -B $$p/build -DCMAKE_BUILD_TYPE=RelWithDebInfo >/dev/null && \
	  cmake --build $$p/build -j && ctest --test-dir $$p/build --output-on-failure || exit 1; done

test-web:
	@for p in $(WEB_PROJECTS); do echo "== $$p"; (cd $$p && npm ci --silent && npm test) || exit 1; done

test-py:
	@for p in $(PY_PROJECTS); do echo "== $$p"; (cd $$p && python -m pytest -q) || exit 1; done

clean:
	@for p in $(CPP_PROJECTS); do rm -rf $$p/build; done
