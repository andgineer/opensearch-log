#!make

# If the first argument is "docs" treat additional "targets" as parameters
ifeq (docs,$(firstword $(MAKECMDGOALS)))
  DOCS_LANGUAGE := $(wordlist 2,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))
  # turn the parameters into do-nothing targets
  $(eval $(DOCS_LANGUAGE):;@:)
endif

.HELP: version ## Show the current version
version:
	@python -c "from opensearch_log.__about__ import __version__; print(__version__)"

.HELP: ver-bug ## Release the current commit as the next patch version (DRY_RUN=1 only previews)
ver-bug:
	python scripts/release.py bug $(if $(DRY_RUN),--dry-run)

.HELP: ver-feature ## Release the current commit as the next minor version (DRY_RUN=1 only previews)
ver-feature:
	python scripts/release.py feature $(if $(DRY_RUN),--dry-run)

.HELP: ver-release ## Release the current commit as the next major version (DRY_RUN=1 only previews)
ver-release:
	python scripts/release.py release $(if $(DRY_RUN),--dry-run)

.HELP: reqs  ## Upgrade requirements including pre-commit
reqs:
	pre-commit autoupdate
	bash ./scripts/compile_requirements.sh
	uv pip install -r requirements.dev.txt

.PHONY: docs # mark as phony so it always runs even we have a docs folder
.HELP: docs  ## Docs preview for the language specified (bg de en es fr ru), like "make docs ru", by default build for English
docs:
	@LANG="$(if $(DOCS_LANGUAGE),$(DOCS_LANGUAGE),en)"; \
	bash ./scripts/build-docs.sh --copy-assets "$$LANG"; \
	(sleep 2 && open -a "Google Chrome" http://127.0.0.1:8000/) & \
	mkdocs serve -f docs/_mkdocs.yml

.HELP: help  ## Display this message
help:
	@grep -E \
		'^.HELP: .*?## .*$$' $(MAKEFILE_LIST) | \
		sort | \
		awk 'BEGIN {FS = ".HELP: |## "}; {printf "\033[36m%-19s\033[0m %s\n", $$2, $$3}'
