// Copyright (C) 2019-2026  The SymbiFlow Authors.
//
// Use of this source code is governed by a ISC-style
// license that can be found in the LICENSE file or at
// https://opensource.org/licenses/ISC
//
// SPDX-License-Identifier: ISC

/*
:name: packed_struct_assign
:description: Test packed struct field assignment and bit-vector equivalence
:tags: 7.2.1
*/

module top ();
    typedef struct packed {
        logic [3:0] opcode;
        logic [3:0] addr;
    } instr_t;

    instr_t instr;

    initial begin
        instr.opcode = 4'hA;
        instr.addr   = 4'h5;

        if (instr !== 8'hA5) $fatal(1, "Expected 8'hA5");
    end
endmoduleS