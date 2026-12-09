#!/usr/bin/env bash
# Scaffolds plugins/heams_memory_<name>/ and configs/memory_systems/<name>.yaml from templates/plugin/.
# Usage: new_plugin.sh <snake_case_name>
set -euo pipefail

name="${1:?Pass a snake_case plugin name, for example graph_notes.}"
if [[ ! "$name" =~ ^[a-z][a-z0-9_]*$ ]]; then
  echo "Plugin name must be snake_case (lower-case letters, digits and underscores): $name" >&2
  exit 1
fi

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
template="$repo_root/templates/plugin"
target="$repo_root/plugins/heams_memory_$name"
config="$repo_root/configs/memory_systems/$name.yaml"
type_name="ocean.$name"
# graph_notes -> GraphNotes.
class_prefix="$(echo "$name" | awk -F_ '{for (i = 1; i <= NF; i++) printf "%s%s", toupper(substr($i, 1, 1)), substr($i, 2)}')"
dash_name="${name//_/-}"

if [[ -e "$target" || -e "$config" ]]; then
  echo "Refusing to overwrite an existing plugin or config: $target, $config" >&2
  exit 1
fi

render() {
  sed -e "s/{{name}}/$name/g" \
      -e "s/{{dash_name}}/$dash_name/g" \
      -e "s/{{type_name}}/$type_name/g" \
      -e "s/{{class_prefix}}/$class_prefix/g" \
      "$1"
}

mkdir -p "$target/src/heams_memory_$name" "$target/tests" "$(dirname "$config")"
render "$template/pyproject.toml" > "$target/pyproject.toml"
render "$template/README.md" > "$target/README.md"
render "$template/package/__init__.py" > "$target/src/heams_memory_$name/__init__.py"
render "$template/package/plugin.py" > "$target/src/heams_memory_$name/plugin.py"
render "$template/tests/test_plugin.py" > "$target/tests/test_plugin.py"
render "$template/memory_system.yaml" > "$config"
cp "$repo_root/LICENSE" "$target/LICENSE"

echo "Created $target"
echo "Created $config"
echo "Next: implement _retain_impl and _recall_impl, then run 'make install test'."
