`include "apb.v"
module tb;
parameter PER_NUM=4;
parameter ADDR_WIDTH=4;
parameter DEPTH=2**ADDR_WIDTH;
parameter DATA_WIDTH=32;
reg pclk_i,pres_i,pwrite_i,penable_i;
reg [ADDR_WIDTH-1:0]paddr_i;
reg [DATA_WIDTH-1:0]pwdata_i;
reg [PER_NUM-1:0]psel_i;
wire pready_o,perror_o;
wire [DATA_WIDTH-1:0]prdata_o;
integer i;
apb dut(pclk_i,pres_i,paddr_i,pwrite_i,pwdata_i,prdata_o,penable_i,psel_i,pready_o,perror_o);
always #5 pclk_i=~pclk_i;

	initial begin
		pclk_i=0;
		pres_i=0;
		pwrite_i=0;
		penable_i=0;
		paddr_i=0;
		pwdata_i=0;
		psel_i=0;
		repeat (2) @(posedge pclk_i);
		pres_i=1;
		writes();
		reads();
	#50;
	$finish;
end
	task writes();
		integer i;
		begin
		i=0;
	repeat (10) begin
		psel_i=4'b0001;
		@(posedge pclk_i);
		paddr_i=i;
		pwdata_i=$random;
		pwrite_i=1;
	//	#1;
		penable_i=1;
		@(posedge pclk_i);
	//	#1;
		wait(pready_o==1);
		penable_i=0;
		i=i+1;
	end
		@(posedge pclk_i);
		penable_i=0;
		pwrite_i=0;
		pwdata_i=0;
		psel_i=0;
	end
	endtask
	task reads();
		integer i;
		begin
		i=0;
		repeat (10) begin
			psel_i=4'b0001;
			@(posedge pclk_i);
			paddr_i=i;
			pwrite_i=0;
	//		#1;
			penable_i=1;
			@(posedge pclk_i);
	//		#1;
			wait(pready_o==1);
			penable_i=0;
			i=i+1;
		end
		@(posedge pclk_i);
			penable_i=0;
			pwrite_i=0;
			psel_i=0;
		end
	endtask

endmodule
