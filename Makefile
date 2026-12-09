.PHONY: help new-plugin install sync-configs test run report

# A HEAMS checkout next to this repository, set up with its own `make setup`.
HEAMS_DIR ?= ../heams
HEAMS_PACKAGE := $(abspath $(HEAMS_DIR))/python_package
# HEAMS only reads configs from its own tree, so ours are copied into this folder of each config directory.
CONFIG_NAMESPACE := heams_memory_plugins
CONFIG_KINDS := agents benchmarks memory_systems runs
PLUGINS := $(wildcard plugins/*)
HEAMS_UV_RUN := uv run --project $(HEAMS_PACKAGE) --no-sync

help: ## Show this help message
	@awk -F':.*?## ' '/^[a-zA-Z0-9_-]+:.*## / {printf "\033[36m%-16s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

new-plugin: ## Scaffold a plugin and its memory-system config (NAME=snake_case_name)
	$(if $(strip $(NAME)),,$(error NAME is required. Use 'make new-plugin NAME=<snake_case_name>'.))
	scripts/new_plugin.sh "$(NAME)"

install: ## Install every plugin into the HEAMS environment; rerun after HEAMS's make setup
	@test -d "$(HEAMS_PACKAGE)/.venv" || { echo "No HEAMS environment at $(HEAMS_PACKAGE). Run 'make setup' in HEAMS or set HEAMS_DIR."; exit 1; }
	@for plugin in $(PLUGINS); do \
		echo "Installing $$plugin"; \
		(cd "$(HEAMS_PACKAGE)" && uv pip install -e "$(CURDIR)/$$plugin") || exit 1; \
	done

sync-configs: ## Copy configs/ into the HEAMS config tree under heams_memory_plugins/
	@for kind in $(CONFIG_KINDS); do \
		target="$(HEAMS_PACKAGE)/configs/$$kind/$(CONFIG_NAMESPACE)"; \
		rm -rf "$$target" && mkdir -p "$$target" && cp -R "configs/$$kind/." "$$target/" || exit 1; \
	done
	@exclude="$(abspath $(HEAMS_DIR))/.git/info/exclude"; \
	pattern="python_package/configs/*/$(CONFIG_NAMESPACE)/"; \
	grep -qxF "$$pattern" "$$exclude" || echo "$$pattern" >> "$$exclude"

test: ## Run every plugin's tests in the HEAMS environment, excluding integration tests
	@for plugin in $(PLUGINS); do \
		$(HEAMS_UV_RUN) pytest "$$plugin/tests" -m "not integration" || exit 1; \
	done

run: sync-configs ## Run configs/runs/<CONFIG>.yaml (CONFIG=... OUTPUT_DIR=results/scratch/<CONFIG>)
	$(if $(strip $(CONFIG)),,$(error CONFIG is required. Use 'make run CONFIG=<run-config-name>'.))
	cd "$(HEAMS_PACKAGE)" && $(HEAMS_UV_RUN) heams run \
		--config "configs/runs/$(CONFIG_NAMESPACE)/$(CONFIG).yaml" \
		--output-dir "$(abspath $(or $(OUTPUT_DIR),results/scratch/$(CONFIG)))"

report: ## Generate report.md files for a results directory (RESULTS_DIR=...)
	$(if $(strip $(RESULTS_DIR)),,$(error RESULTS_DIR is required. Use 'make report RESULTS_DIR=<directory>'.))
	cd "$(HEAMS_PACKAGE)" && $(HEAMS_UV_RUN) heams generate-report --results-dir "$(abspath $(RESULTS_DIR))"
