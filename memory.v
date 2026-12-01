module memory(clk,rst,wr_rd,addr,w_data,r_data,valid,ready);
parameter WIDTH=8;
parameter DEPTH=32;
parameter ADDR_WIDTH=$clog2(DEPTH);
	input clk,rst,wr_rd,valid;
	input [ADDR_WIDTH-1:0]addr;
	input [WIDTH-1:0]w_data;
	output reg ready;
	output reg [WIDTH-1:0]r_data;
	reg [WIDTH-1:0]mem[DEPTH-1:0];
	integer i;

	always @(posedge clk)begin
		if(rst==1)begin
			ready=0;
			r_data=0;
			for(i=0;i<DEPTH;i=i+1)
			mem[i]=0;
		end
		else begin
			if(valid==1)begin
			ready=1;
			if(wr_rd==1)mem[addr]=w_data;
			else r_data=mem[addr];
			end
		else ready=0;
		end
	end
endmodule
