# Run the tests of every project and rebuild every analysis. Each project owns
# its build: Python projects have a pyproject.toml, R packages a DESCRIPTION,
# dbt projects a dbt_project.yml. Each analysis has a run.sh or a Makefile.

PY_PROJECTS  := $(patsubst %/pyproject.toml,%,$(wildcard projects/*/pyproject.toml))
R_PROJECTS   := $(patsubst %/DESCRIPTION,%,$(wildcard projects/*/DESCRIPTION))
DBT_PROJECTS := $(patsubst %/dbt_project.yml,%,$(wildcard projects/*/dbt_project.yml))
ANALYSES     := $(patsubst %/run.sh,%,$(wildcard analyses/*/run.sh))

.PHONY: test test-py test-r test-dbt analyses clean

test: test-py test-r test-dbt

test-py:
	@for p in $(PY_PROJECTS); do echo "== $$p"; (cd $$p && python -m pytest -q) || exit 1; done

test-r:
	@for p in $(R_PROJECTS); do echo "== $$p"; Rscript -e "devtools::test('$$p')" || exit 1; done

test-dbt:
	@for p in $(DBT_PROJECTS); do echo "== $$p"; (cd $$p && dbt build) || exit 1; done

analyses:
	@for a in $(ANALYSES); do echo "== $$a"; (cd $$a && sh run.sh) || exit 1; done

clean:
	rm -rf data/processed/*
