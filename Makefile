# -----------------------------------------------------------------------------
# help
# -----------------------------------------------------------------------------

.DEFAULT_GOAL := help

.PHONY: help
help: ## show targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-18s %s\n", $$1, $$2}'

# -----------------------------------------------------------------------------
# venv
# -----------------------------------------------------------------------------

PYTHON_VERSION := 3.12.13
VENV := .venv

.PHONY: venv
venv: ## create .venv if not exists
	@if [ -d "$(VENV)" ]; then \
		echo "$(VENV) exists. Skipping virtual environment creation."; \
	else \
		uv python pin ${PYTHON_VERSION}; \
		uv venv $(VENV) --prompt ${VENV} --python ${PYTHON_VERSION}; \
	fi

.PHONY: venv-clean
venv-clean: ## delete .venv if exists
	@if [ -d "$(VENV)" ]; then \
		rm -rf $(VENV); \
		echo "removed virtual environment $(VENV)"; \
	else \
		echo "virtual environment $(VENV) does not exist - nothing to clean."; \
	fi

# -----------------------------------------------------------------------------
# dependencies
# -----------------------------------------------------------------------------

.PHONY: sync
sync: ## install core dependencies
	uv sync

.PHONY: sync-dev
sync-dev: ## install dev dependencies
	uv sync --dev

.PHONY: sync-all
sync-all: ## install all dependencies
	uv sync --all-groups

# -----------------------------------------------------------------------------
# pytest
# -----------------------------------------------------------------------------

.PHONY: test
test: ## pytest all tests
	uv run pytest $(ARGS)

.PHONY: test-fast
test-fast: ## pytest excluding slow tests
	uv run pytest -m "not slow" $(ARGS)

.PHONY: test-cov
test-cov: ## pytest all tests + coverage
	uv run pytest --cov=src --cov-report=term-missing --cov-report=html $(ARGS)

# -----------------------------------------------------------------------------
# ruff & mypy
# -----------------------------------------------------------------------------

# make ruff-check-fix ARGS="--select I"
# make ruff-check ARGS="--select I"
# make ruff-format-fix ARGS="src/example.py"
# make typecheck ARGS="--strict"
# make hooks-run ARGS="ruff"

.PHONY: ruff-check
ruff-check: ## ruff check (no fixes)
	uv run ruff check $(ARGS) .

.PHONY: ruff-format
ruff-format: ## ruff format (no fixes)
	uv run ruff format --check $(ARGS) .

.PHONY: ruff
ruff: ruff-check ruff-format ## ruff check + format (no fixes)

.PHONY: ruff-check-fix
ruff-check-fix: ## ruff check
	uv run ruff check --fix $(ARGS) .

.PHONY: ruff-format-fix
ruff-format-fix: ## ruff format
	uv run ruff format $(ARGS) .

.PHONY: ruff-fix
ruff-fix: ruff-check-fix ruff-format-fix ## ruff check and format

.PHONY: typecheck
typecheck: ## mypy type checker
	uv run mypy $(ARGS) src/

# -----------------------------------------------------------------------------
# pre-commit hooks
# -----------------------------------------------------------------------------

.PHONY: hooks-install
hooks-install: ## install pre-commit hooks (once per clone)
	uv run pre-commit install

.PHONY: hooks-run
hooks-run: ## run pre-commit hooks on all files
	uv run pre-commit run --all-files

# -----------------------------------------------------------------------------
# cleanup
# -----------------------------------------------------------------------------

.PHONY: clean
clean: ## Remove generated files and caches
	rm -rf .pytest_cache .ruff_cache .mypy_cache .coverage htmlcov dist build
	find . -type d -name "__pycache__" -prune -exec rm -rf {} +
	find . -type f -name "*.pyc" -delete

.PHONY: clean-venv
clean-venv: venv-clean ## alias of venv-clean
