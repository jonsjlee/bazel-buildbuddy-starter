"""Tiny library + script demonstrating Bazel + uv wiring.

Imports `httpx` to prove the @pypi hub resolves third-party deps from
uv.lock. The greeting itself doesn't need the network.
"""

import sys

import httpx


def greet(name: str) -> str:
    """Return a greeting that includes the installed httpx version."""
    return f"hello, {name} — httpx {httpx.__version__} is wired up"


def main() -> None:
    name = sys.argv[1] if len(sys.argv) > 1 else "world"
    print(greet(name))


if __name__ == "__main__":
    main()
