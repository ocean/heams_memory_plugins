"""HEAMS memory plugin for {{name}}."""

from __future__ import annotations

from pathlib import Path
from typing import Any, Literal

from heams.memory_systems.api import (
    BaseMemoryConfig,
    BaseMemorySystem,
    MemoryEventTarget,
    MemoryOperationResult,
    MemoryPlugin,
    MemoryRuntimeContext,
    ModelUsage,
)

TYPE_NAME = "{{type_name}}"


class {{class_prefix}}MemoryConfig(BaseMemoryConfig):
    """Settings for {{name}}; YAML selects this plugin with `type: {{type_name}}`."""

    type: Literal["{{type_name}}"] = "{{type_name}}"


class {{class_prefix}}MemorySystem(BaseMemorySystem):
    """Adapts {{name}} to the HEAMS retain and recall contract."""

    config: {{class_prefix}}MemoryConfig

    def __init__(
        self,
        config: {{class_prefix}}MemoryConfig,
        *,
        storage_dir: Path,
        event_sink: MemoryEventTarget | None = None,
        run_context: dict[str, Any] | None = None,
    ) -> None:
        super().__init__(
            config,
            storage_dir=storage_dir,
            event_sink=event_sink,
            run_context=run_context,
        )

    def model_usage(self) -> list[ModelUsage] | None:
        # None means "not reported"; return UsageCounter totals once model calls are counted.
        return None

    def _retain_impl(
        self,
        content: str,
        metadata: dict[str, Any],
    ) -> MemoryOperationResult:
        raise NotImplementedError("Store the content in {{name}} and report write_count.")

    def _recall_impl(self, query: str, top_k: int) -> MemoryOperationResult:
        raise NotImplementedError(
            "Search {{name}} and return items formatted with render_tool_memory_entry."
        )


def _create_memory(
    config: BaseMemoryConfig,
    runtime: MemoryRuntimeContext,
) -> BaseMemorySystem:
    if not isinstance(config, {{class_prefix}}MemoryConfig):
        raise TypeError(f"Expected {{class_prefix}}MemoryConfig, got {type(config).__name__}.")
    return {{class_prefix}}MemorySystem(
        config=config,
        storage_dir=runtime.storage_dir,
        event_sink=runtime.event_sink,
        run_context=runtime.run_context,
    )


plugin = MemoryPlugin(
    type_name=TYPE_NAME,
    config_model={{class_prefix}}MemoryConfig,
    create=_create_memory,
)
