#!/usr/bin/env python3
# -*- coding: utf-8 -*-
#
# Copyright (C) 2020 The SymbiFlow Authors.
#
# Use of this source code is governed by a ISC-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/ISC
#
# SPDX-License-Identifier: ISC

from BaseRunner import BaseRunner
from distutils.util import strtobool


class Surelog(BaseRunner):
    def __init__(self):
        super().__init__("Surelog", "surelog")

        self.submodule = "third_party/tools/Surelog"
        self.url = f"https://github.com/chipsalliance/Surelog/tree/{self.get_commit()}"

    def prepare_run_cb(self, tmp_dir, params):
        self.cmd = [self.executable, '-nopython', '-parse']

        # No runner reads the UHDM database, and writing it is the largest
        # cost on the big designs: 160 s of bp_multicore_4's 460 s, and a
        # 6.8 GB file.
        self.cmd.append('-nouhdm')

        if params['mode'] in ["parsing", "preprocessing"]:
            self.cmd.append('-noelab')
        elif "uvm" not in params["tags"]:
            # Elaborate the UHDM model in memory (it is still not written):
            # the semantic checks (UhdmLint -- unpacked-array shapes, enum
            # and class assignment compatibility, illegal constructor calls,
            # wire LHS in procedural code, ...) run on the elaborated model
            # only.  Without it ~75 should-fail tests are accepted.
            # Not on UVM testbenches: elaborating all of UVM exceeds the
            # 900 s timeout on most of them, and its hierarchical-reference
            # binding still reports false errors there (145 rows).
            self.cmd.append('-elabuhdm')

        # silence surelog
        self.cmd.append("-nonote")
        self.cmd.append("-noinfo")
        self.cmd.append("-nowarning")

        # force sverilog mode for .v files
        if "black-parrot" in params["tags"]:
            self.cmd.append('-sverilog')

        if "basejump" in params["tags"]:
            self.cmd.append('-sverilog')

        if "ivtest" in params["tags"]:
            self.cmd.append('-sverilog')

        top = params['top_module'].strip()
        if top:
            # Two argv entries: Surelog does not split '--top-module X' and
            # silently elaborates every uninstantiated module as a top.
            self.cmd += ['--top-module', top]

        # lowmem option
        if "black-parrot" in params["tags"]:
            self.cmd.append('-lowmem')

        for define in params['defines']:
            self.cmd.append('-D' + define)

        # regular options
        for incdir in params['incdirs']:
            self.cmd.append('-I' + incdir)

        self.cmd += params['files']

    def is_success_returncode(self, rc, params):
        # We're only interested in
        # syntax, fatal and errors.
        return rc & 0x07 == 0
