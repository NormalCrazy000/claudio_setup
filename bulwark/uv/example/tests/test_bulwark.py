"""Checks that the example project can import bulwark."""

import importlib


def test_bulwark_is_importable():
    """The bulwark package is installed and importable."""
    assert importlib.import_module("bulwark").__name__ == "bulwark"
