`include "syn_fifo.v"
module tb;
parameter FIFO_SIZE=16;
parameter WIDTH=8;
parameter PTR_WIDTH=$clog2(FIFO_SIZE);
	reg clk,rst,wr_en,rd_en;
	reg [WIDTH-1:0]wdata;
	wire [WIDTH-1:0]rdata;
	wire full,overflow,empty,underflow;
	syn_fifo dut(clk,rst,wr_en,rd_en,wdata,rdata,full,overflow,empty,underflow);
	integer i,j,num_writes,num_reads,seed;
	always #5 clk=~clk;
	initial begin
	seed=76576;
	clk=0;
	rst=1;
	wr_en=0;
	rd_en=0;
	wdata=0;
	repeat (2) @(posedge clk);
	
	rst=0;
	writes(FIFO_SIZE);
	reads(FIFO_SIZE);
	#50;
	$finish;
end
	
	//write
	task writes(input integer num_writes);begin
	for(i=0;i<num_writes;i=i+1)begin
 		@(posedge clk);
 		wr_en=1;
 		wdata=$random(seed);
 		//wdata=$urandom_range(1,100);
	end
		@(posedge clk);
		wr_en=0;
		wdata=0;
	end
	endtask

	//reads
	task reads(input integer num_reads);begin
	for(j=0;j<num_reads;j=j+1)begin
		@(posedge clk);
		rd_en=1;
	end
		@(posedge clk);
		rd_en=0;
	end
	endtask

endmodule
