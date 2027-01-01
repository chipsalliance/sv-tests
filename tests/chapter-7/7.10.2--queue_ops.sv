// Copyright (C) 2019-2021  The SymbiFlow Authors.
//
// Use of this source code is governed by a ISC-style
// license that can be found in the LICENSE file or at
// https://opensource.org/licenses/ISC
//
// SPDX-License-Identifier: ISC

/*
:name: queue_ops
:description: test basic SystemVerilog queue operations (push_back, pop_front, size)
:tags: 7.10.2
:type: simulation elaboration parsing
*/

module top();
    int q[$];
    int v;

    initial begin
        q.push_back(10);
        q.push_back(20);
        q.push_back(30);

        if (q.size() != 3)
            $fatal(1, "Expected queue size 3, got %0d", q.size());

        v = q.pop_front();
        if (v != 10)
            $fatal(1, "Expected popped value 10, got %0d", v);

        if (q.size() != 2)
            $fatal(1, "Expected queue size 2 after pop_front, got %0d", q.size());
    end
endmodule