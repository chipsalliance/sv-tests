// Copyright (C) 2019-2026  The SymbiFlow Authors.
//
// Use of this source code is governed by a ISC-style
// license that can be found in the LICENSE file or at
// https://opensource.org/licenses/ISC
//
// SPDX-License-Identifier: ISC

/*
:name: enum_fsm_methods
:description: Test enum methods (first, last, next) in a simple FSM state transition
:tags: 6.19.4
*/

module top ();
    typedef enum logic [1:0] {
        IDLE  = 2'b00,
        FETCH = 2'b01,
        EXEC  = 2'b10,
        DONE  = 2'b11
    } state_t;

    state_t state;

    initial begin
        state = state.first();
        if (state !== IDLE) $fatal(1, "Expected IDLE");

        state = state.next();
        if (state !== FETCH) $fatal(1, "Expected FETCH");

        state = state.last();
        if (state !== DONE) $fatal(1, "Expected DONE");
    end
endmodule