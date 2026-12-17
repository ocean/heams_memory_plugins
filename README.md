# heams_memory_plugins

Memory-system plugins for [HEAMS](https://github.com/milatechtransfer/heams),
the Holistic Evaluation of Agent Memory Systems framework, with the configs and
results of benchmarking them and evaluating them using the in-development [Agent Memory System Card](https://github.com/mila-iqia/agent-memory-system-card).

## Layout

| Path | Holds |
|------|-------|
| `plugins/` | One package per memory system, each exposing a `heams.memory_systems` entry point |
| `configs/` | HEAMS configs for these plugins: `agents/`, `benchmarks/`, `memory_systems/` and `runs/` |
| `results/published/` | Reports of runs published from this repository |
| `results/scratch/` | Local runs; ignored by git |
| `templates/plugin/` | The template `make new-plugin` renders |

## Setup

Clone HEAMS next to this repository and set it up:

```sh
git clone https://github.com/milatechtransfer/heams.git ../heams
make -C ../heams setup
cp ../heams/.env_template ../heams/.env   # then fill in the keys you need
```

Then install the plugins into the HEAMS environment:

```sh
make install
```

HEAMS's `make setup` resets its environment to its lock file, so run
`make install` again after it. To use a HEAMS checkout somewhere else, pass
`HEAMS_DIR=<path>` to any target.

## Adding a plugin

```sh
make new-plugin NAME=graph_notes
```

This creates `plugins/heams_memory_graph_notes/` with config type
`ocean.graph_notes`, and `configs/memory_systems/graph_notes.yaml`. Implement
`_retain_impl` and `_recall_impl` in its `plugin.py`, following
[Adding a memory system](https://github.com/milatechtransfer/heams/blob/main/python_package/docs/adding-memory-system.md),
then:

```sh
make install test
```

## Running benchmarks

HEAMS only reads configs from its own `configs/` tree. `make run` first copies
this repository's `configs/` into it, under a `heams_memory_plugins/` folder of
each config directory, and hides those copies from the HEAMS checkout's git.

A run config in `configs/runs/` therefore refers to this repository's
components with the `heams_memory_plugins/` prefix, and can use HEAMS's own
agents and benchmarks directly:

```yaml
run_name: graph_notes_locomo
experiments:
  - name: graph_notes_locomo
    agent_config_file: campaigns/locomo.yaml
    memory_system_config_file: heams_memory_plugins/graph_notes.yaml
    benchmark_config_file: smoke_campaign/locomo.yaml
```

```sh
make run CONFIG=graph_notes_locomo
make report RESULTS_DIR=results/scratch/graph_notes_locomo
```

Scores only compare across runs that use the same agent model and judge model.
Each published result states both.

## Licence

Apache License 2.0; see [LICENSE](LICENSE).
