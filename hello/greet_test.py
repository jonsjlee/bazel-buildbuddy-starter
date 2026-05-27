from hello.greet import greet


def test_greet_uses_name() -> None:
    assert "jonas" in greet("jonas")


def test_greet_reports_httpx_version() -> None:
    assert "httpx" in greet("world")
