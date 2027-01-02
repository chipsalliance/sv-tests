# SystemVerilog Tester

[![License](https://img.shields.io/github/license/chipsalliance/sv-tests.svg)](https://github.com/chipsalliance/sv-tests/blob/master/LICENSE)
[![Build Status](https://github.com/chipsalliance/sv-tests/workflows/sv-tests-ci/badge.svg?branch=master)](https://github.com/chipsalliance/sv-tests/actions)

The purpose of this project is to find all the supported and missing SystemVerilog features in various Verilog tools.

The report generated from the last passing master build can be viewed [on a dedicated dashboard:](https://chipsalliance.github.io/sv-tests-results/)
[![Grid](./img/sv-test-grid.png)](https://chipsalliance.github.io/sv-tests-results/)

History of the builds is also tracked and can be seen [on a separate page:](https://chipsalliance.github.io/sv-tests-results/history)
[![History](./img/sv-test-history.png)](https://chipsalliance.github.io/sv-tests-results/history)

# Running

Initialize the submodules:

```bash
git submodule update --init --recursive
```

Install all the python dependencies and make sure the installed binaries can be called.

```bash
pip3 install --user -r conf/requirements.txt
export PATH=~/.local/bin:$PATH
```

Build tools (optional, tools from `PATH` can be used):

```bash
make -k runners
```

And then just run:

```bash
make generate-tests -j$(nproc)
make -j$(nproc)
```

This should generate many log files for all the tools/tests combinations and an `out/report.html` file with a summary of the tested features and tools.

If you don't want to generate the report file, but are interested in just running all the tests, you can run:

```bash
make tests
```

### Running one runner or a single test

By default `make` discovers every runner in `tools/runners` and creates a target for each runner/test pair. To restrict a run to one runner, override `RUNNERS` on the command line:

```bash
make RUNNERS=Verilator tests
```

`RUNNERS` also accepts a space-separated list, for example `make RUNNERS="Verilator Icarus" tests`. Run `make info` to see which runners are currently detected.

To run a single test, ask `make` for that test's log target. The log path is `out/logs/<runner>/<path-to-test>.log`:

```bash
make out/logs/Verilator/tests/chapter-11/11.10.1--string_copy.sv.log
```

The runner can also be invoked directly. `tools/runner` imports the runner module from `RUNNERS_DIR`, so that variable (and the other paths below) must be exported; omitting `RUNNERS_DIR` produces `Unable to load runner module: No module named 'Verilator'`. `--out` is still required, and using the same path as `make` keeps the reports consistent:

```bash
OUT_DIR=./out CONF_DIR=./conf TESTS_DIR=./tests \
RUNNERS_DIR=./tools/runners THIRD_PARTY_DIR=./third_party \
./tools/runner \
  --runner Verilator \
  --test tests/chapter-11/11.10.1--string_copy.sv \
  --out out/logs/Verilator/tests/chapter-11/11.10.1--string_copy.sv.log
```

## Adding new test cases

Adding a new test case is a two step process.
First you create the test case itself which should use only a minimal required subset of SystemVerilog to test a particular feature.
Additionally each test should cover only a single feature.
If the test must use several features, each of those must be also covered in separate test cases.

After creating a new test case it must be correctly tagged:

* `name` - must be unique and should be directly related to what the test case covers.
* `description` - should provide a short description that will be visible in the report page.
* `should_fail_because` - must be used if the test is expected to fail and should contain the reason of failure.
* `files` - is a list of files used by this test case, can be omitted to use only the main file with metadata.
* `incdirs` - can be used to provide a list of include directories, can be omitted to use only the default ones.
* `top_module` - optional, allows to specify which module is the top one.
* `tags` - tag must be used to specify which part of SystemVerilog specification this test case covers.
* `defines` - provides a list of macros for preprocessor.
* `simvariants` - optional, a list to run a simulation multiple times, each with a different argument.

  If the test case uses several SystemVerilog features, only the feature directly tested should be included in tags.
  List of existing tags is located in `conf/lrm.conf`.

Finally the file containing the test case and metadata should be placed in `tests/chapter-([0-9]+)/` subdirectory based on the `tags` fields specified earlier.

## Importing existing tests from a test suite/core/tool

1. Add the tests as a submodule to this repository via `git submodule add <git_url> third_party/<category>/<name>`.
   If you want to add tests from a tool that is already in `third_party/tools` you can skip this step.
2. Add a new tag named `<name>` to `conf/lrm.conf` together with a short description.
3. Generate wrapper `.sv` files by either:
   * Adding a new config to `conf/generators/meta-path/` that will be used by `generators/path_generator`.
   * Adding a new generator script to `generators/` that will create required wrappers.

   First method works well with test suites in which each test case is contained in a separate Verilog file.
   If the test suite provides metadata that must be processed or you are importing an IP core then you should create custom generator script.

   Use tag that you added in the previous step.

## Adding a new tool

1. Add the tool as a submodule to this repository via `git submodule add <git_url> third_party/tools/<name>`.
2. Add a target for building and installing the tool manually in `tools/runners.mk`
3. Create a new runner script in `tools/runners/<name>.py` that will contain a subclass of `BaseRunner` named `<name>`.
   This subclass will need to at least implement the following methods:
   * `__init__` to provide general information about the tool.
   * `prepare_run_cb` to prepare correct tool invocation that will be used during tests.

   If the new tool is a Python library, reimplement `run` and other supporting methods instead of implementing `prepare_run_cb`.

## Supported tools

* [Yosys](https://github.com/yosysHQ/yosys)
* [Odin II](https://verilogtorouting.org)
* [Verilator](https://verilator.org)
* [Icarus](http://iverilog.icarus.com)
* [slang](https://github.com/MikePopoloski/slang)
* [sv2v(zachjs)](https://github.com/zachjs/sv2v)
* [tree-sitter-systemverilog](https://github.com/gmlarumbe/tree-sitter-systemverilog)
* [tree-sitter-verilog](https://github.com/tree-sitter/tree-sitter-verilog)
* [sv-parser](https://github.com/dalance/sv-parser)
* [moore](http://llhd.io)
* [verible](https://github.com/google/verible)
* [circt-verilog](https://github.com/llvm/circt)
* [yosys-slang](https://github.com/povik/yosys-slang)
* [uhdm2rtlil](https://github.com/chipsalliance/uhdm2rtlil)
