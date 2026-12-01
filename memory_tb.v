`include "memory.v"
module tb;
parameter WIDTH=8;
parameter DEPTH=16;
parameter ADDR_WIDTH=$clog2(DEPTH);
	reg clk,rst,wr_rd,valid;
	reg [WIDTH-1:0]w_data;
	reg [ADDR_WIDTH-1:0]addr;
	wire ready;
	wire [DEPTH-1:0]r_data;
	integer i;
	memory dut(clk,rst,wr_rd,addr,w_data,r_data,valid,ready);
	always #5 clk=~clk;
	initial begin
	clk=0;
	rst=1;
	wr_rd=0;
	addr=0;
	w_data=0;
	valid=0;
	repeat (2) @(posedge clk);
	rst=0;

	//write 
	for(i=0;i<DEPTH;i=i+1)begin
	@(posedge clk);
	wr_rd=1;
	addr=i;
	w_data=$urandom_range(1,100);
	valid=1;
	wait(ready==1);
	end
	//reads
	for(i=0;i<DEPTH;i=i+1)begin
	@(posedge clk);
	wr_rd=0;
	addr=i;
	valid=1;
	wait(ready==1);
	end
	#50;
	$finish;
end

endmodule
