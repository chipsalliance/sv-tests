// SPDX-License-Identifier: ISC

/*
:name: unbased-unsized-ones-context
:description: Contrast contextual filling with self-determined width of '1
:type: simulation elaboration parsing
:tags: 5.7.1
*/
module top;
    logic [39:0] contextual_ones;
    logic [39:0] concatenated_one;

    initial begin
        contextual_ones = '1;
        concatenated_one = {'1};
        $display(":assert: (1 == %d)", contextual_ones === 40'hff_ffff_ffff);
        $display(":assert: (1 == %d)", concatenated_one === 40'h00_0000_0001);
    end
endmodule
