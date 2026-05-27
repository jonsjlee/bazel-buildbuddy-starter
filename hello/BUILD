load("@aspect_rules_py//py:defs.bzl", "py_binary", "py_library", "py_test")

package(default_visibility = ["//visibility:private"])

py_library(
    name = "greet_lib",
    srcs = [
        "__init__.py",
        "greet.py",
    ],
    deps = ["@pypi//httpx"],
)

py_binary(
    name = "greet",
    srcs = ["greet.py"],
    deps = [":greet_lib"],
)

py_test(
    name = "greet_test",
    srcs = ["greet_test.py"],
    # `pytest_main = True` injects a pytest entry-point so the test
    # file can be plain pytest-style (`def test_foo(): ...`) instead
    # of having to declare its own `if __name__ == "__main__"`.
    pytest_main = True,
    deps = [
        ":greet_lib",
        "@pypi//pytest",
    ],
)
