#!/usr/bin/env python3
# -*- coding: utf-8 -*-
#
# Copyright (C) 2026 The SymbiFlow Authors.
#
# Use of this source code is governed by a ISC-style
# license that can be found in the LICENSE file or at
# https://opensource.org/licenses/ISC
#
# SPDX-License-Identifier: ISC

from BaseRunner import BaseRunner
import os


class ferrooxide(BaseRunner):
    def __init__(self):
        super().__init__(
            'ferrooxide', 'ferrooxide', {
                'preprocessing', 'parsing', 'elaboration', 'simulation',
                'simulation_without_run'
            })

        self.submodule = "third_party/tools/ferrooxide"
        self.url = f"https://github.com/freand76/ferrooxide/tree/{self.get_commit()}"

    def prepare_run_cb(self, tmp_dir, params):
        self.cmd = [self.executable, '-q']

        if params['mode'] in ['preprocessing', 'parsing']:
            self.cmd.append('--parse-only')
        elif params['mode'] in ['elaboration', 'simulation_without_run']:
            self.cmd.append('--elab-only')

        if params['top_module'] != '':
            self.cmd += ['-s', params['top_module']]

        for incdir in params['incdirs']:
            self.cmd.append('-I' + incdir)

        # UVM without its DPI C code (ferrooxide has no DPI): its SystemVerilog
        # fallbacks, as for Verilator
        self.cmd.append('-DUVM_NO_DPI')

        for define in params['defines']:
            self.cmd.append('-D' + define)

        self.cmd += params['files']

        if params['mode'] != 'simulation' or not params['simvariants']:
            return

        # Each simulation variant is a separate run with its own plusargs
        scr = os.path.join(tmp_dir, 'scr.sh')
        with open(scr, 'w') as f:
            f.write('set -x\n')
            for variant in params['simvariants']:
                f.write(f'{self.executable} "$@" +{variant} || exit $?\n')
        self.cmd = ['sh', 'scr.sh'] + self.cmd[1:]

    def get_version(self):
        # ferrooxide has no version option, use the submodule commit
        return f"{self.name} {self.get_commit()[:8]}"
