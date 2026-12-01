`include "memory.v"
module tb;
parameter WIDTH=8;
parameter DEPTH=32;
parameter ADDR_WIDTH=$clog2(DEPTH);
	reg clk,rst,wr_rd,valid;
	reg [WIDTH-1:0]w_data;
	reg [ADDR_WIDTH-1:0]addr;
	wire ready;
	wire [WIDTH-1:0]r_data;
	integer i;

	reg[25*8-1:0]test_name;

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

	$value$plusargs("test_name=%0s",test_name);
	case(test_name)
	"1WR" : begin 
		writes(5,1);
	end
	"5WR": begin
		writes(10,5);
	end
	"1WR_1RD" : begin
		writes(10,1);
		reads(10,1);
	end
	"5WR_5RD": begin
		writes(10,5);
		reads(10,5);
	end
	"FD_WR_FD_RD":begin
		writes(0,DEPTH);
		reads(0,DEPTH);
	end
	"BD_WR_BD_RD":begin
		bd_writes();
		bd_reads();
	end
	"FD_WR_BD_RD":begin
		writes(0,DEPTH);
		bd_reads();
	end
	"BD_WR_FD_RD":begin
		bd_writes();
		reads(0,DEPTH);
	end
	"1ST_QUATOR":begin
		writes(0,(DEPTH/4));
		reads(0,(DEPTH/4));
	end
	"2ND_QUATOR":begin
		writes((DEPTH/4),(DEPTH/4));
		reads((DEPTH/4),(DEPTH/4));
	end
	"3RD_QUATOR":begin
		writes((DEPTH/2),(DEPTH/4));
		reads((DEPTH/2),(DEPTH/4));
	end
	"4TH_QUATOR":begin
		writes(3*(DEPTH/2),(DEPTH/4));
		reads(3*(DEPTH/2),(DEPTH/4));
	end
	"CONSECUTIVE":begin
		for(i=0;i<5;i=+1)consecutive(i);
	end
	endcase
	
	#50;
	$finish;
end
	task writes(input reg[ADDR_WIDTH-1:0]start_loc,input reg[ADDR_WIDTH:0]num_loc);
	begin
 		for(i=start_loc;i<(start_loc+num_loc);i=i+1)begin
 		@(posedge clk);
 		wr_rd=1;
 		addr=i;
 		w_data=$urandom_range(1,200);
 		valid=1;
 		wait(ready==1);
 		end
		@(posedge clk);
		wr_rd=0;
		w_data=0;
		addr=0;
		valid=0;
	end
	endtask

	task reads(input reg[ADDR_WIDTH-1:0]start_loc,input reg[ADDR_WIDTH:0]num_loc);
	begin
 		for(i=start_loc;i<(start_loc+num_loc);i=i+1)begin
 		@(posedge clk);
 		wr_rd=0;
 		addr=i;
 		valid=1;
 		wait(ready==1);
 		end
 		@(posedge clk);
		wr_rd=0;
		addr=0;
		valid=0;
	end
	endtask

	task bd_writes();
	$readmemh("input.hex",dut.mem);
	endtask

	task bd_reads();
	$writememh("output.hex",dut.mem);
	endtask
	
	task consecutive(input integer N);begin
	//writes
		@(posedge clk);
 		wr_rd=1;
 		addr=i;
 		w_data=$urandom_range(1,200);
 		valid=1;
 		wait(ready==1);
		@(posedge clk);
		wr_rd=0;
		w_data=0;
		addr=0;
		valid=0;
		//reads
		@(posedge clk);
 		wr_rd=0;
 		addr=i;
 		valid=1;
 		wait(ready==1);
 		
 		@(posedge clk);
		wr_rd=0;
		addr=0;
		valid=0;
	end
	endtask

endmodule




