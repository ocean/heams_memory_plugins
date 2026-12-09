import pytest
from pydantic import ValidationError

from heams_memory_{{name}} import {{class_prefix}}MemoryConfig, plugin


def test_plugin_type_matches_config() -> None:
    assert plugin.type_name == {{class_prefix}}MemoryConfig().type


def test_config_rejects_unknown_fields() -> None:
    with pytest.raises(ValidationError):
        {{class_prefix}}MemoryConfig(not_a_setting=True)
