// Copyright (C) 2019-2026 The SymbiFlow Authors.
//
// Use of this source code is governed by a ISC-style
// license that can be found in the LICENSE file or at
// https://opensource.org/licenses/ISC
//
// SPDX-License-Identifier: ISC

/*
:name: case_range_check
:description: basic case statement with bit-slice matching test
:tags: 12.5
:type: simulation elaboration parsing
:unsynthesizable: 0
*/
module top();
  logic [2:0] opcode;
  logic [3:0] result;

  function automatic logic [3:0] decode(input logic [2:0] op);
    case (op)
      3'b000: return 4'h1;
      3'b001: return 4'h2;
      3'b010: return 4'h4;
      3'b011: return 4'h8;
      default: return 4'hF;
    endcase
  endfunction

  initial begin
    opcode = 3'b000; result = decode(opcode);
    if (result !== 4'h1) $fatal(1, "op=000 failed: %h", result);

    opcode = 3'b010; result = decode(opcode);
    if (result !== 4'h4) $fatal(1, "op=010 failed: %h", result);

    opcode = 3'b111; result = decode(opcode);
    if (result !== 4'hF) $fatal(1, "op=111 failed: %h", result);

    $display("PASS: case_range_check");
  end
endmodule