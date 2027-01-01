// Copyright (C) 2019-2026 The SymbiFlow Authors.
//
// Use of this source code is governed by a ISC-style
// license that can be found in the LICENSE file or at
// https://opensource.org/licenses/ISC
//
// SPDX-License-Identifier: ISC

/*
:name: unique_if_multi_branch
:description: unique if multi-branch bit-vector evaluation test
:tags: 12.4.2.1
:type: simulation elaboration parsing
:unsynthesizable: 0
*/
module top();
  logic [1:0] sel;
  logic [7:0] out_val;

  function automatic logic [7:0] eval_unique(input logic [1:0] s);
    logic [7:0] res;
    unique if (s == 2'b00)
      res = 8'h11;
    else if (s == 2'b01)
      res = 8'h22;
    else if (s == 2'b10)
      res = 8'h33;
    else
      res = 8'h44;
    return res;
  endfunction

  initial begin
    sel = 2'b00; out_val = eval_unique(sel);
    if (out_val !== 8'h11) $fatal(1, "sel=00 failed: %h", out_val);

    sel = 2'b01; out_val = eval_unique(sel);
    if (out_val !== 8'h22) $fatal(1, "sel=01 failed: %h", out_val);

    sel = 2'b10; out_val = eval_unique(sel);
    if (out_val !== 8'h33) $fatal(1, "sel=10 failed: %h", out_val);

    sel = 2'b11; out_val = eval_unique(sel);
    if (out_val !== 8'h44) $fatal(1, "sel=11 failed: %h", out_val);

    $display("PASS: unique_if_multi_branch");
  end
endmodule