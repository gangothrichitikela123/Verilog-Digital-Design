module apb(pclk_i,pres_i,paddr_i,pwrite_i,pwdata_i,prdata_o,penable_i,psel_i,pready_o,perror_o);
parameter PER_NUM=4;
parameter ADDR_WIDTH=4;
parameter DEPTH=2**ADDR_WIDTH;
parameter DATA_WIDTH=32;
parameter S_IDLE=3'b001;
parameter S_SETUP=3'b010;
parameter S_ACCESS=3'b100;
input pclk_i,pres_i,pwrite_i,penable_i;
input [ADDR_WIDTH-1:0]paddr_i;
input [DATA_WIDTH-1:0]pwdata_i;
input [PER_NUM-1:0]psel_i;
output reg pready_o,perror_o;
output reg [DATA_WIDTH-1:0]prdata_o;
reg [DATA_WIDTH-1:0]apb[DEPTH-1:0];
reg [2:0]state,next_state;
integer i;

	always @(posedge pclk_i)begin
		if(!pres_i)begin
			pready_o=0;
			perror_o=0;
			prdata_o=0;
			for(i=0;i<DEPTH;i=i+1)begin
				apb[i]=0;
			end
			state<=S_IDLE;
			next_state<=state;
		end
		else begin	
			state=next_state;
		end
	end
	always @(*)begin
		if(pres_i==1)begin
			state=next_state;
			case(state)
				S_IDLE:begin
					if(psel_i!=0 && penable_i==0)begin
						next_state=S_SETUP;
					end
					else begin
						next_state=S_IDLE;
					end
				end
				S_SETUP:begin
					if(psel_i!=0 && penable_i==1)begin
						next_state=S_ACCESS;
						pready_o=1;
						if(pwrite_i)apb[paddr_i]=pwdata_i;
						else prdata_o=apb[paddr_i];
					end
				end
				S_ACCESS:begin
					if(pready_o==0)next_state=S_ACCESS;
					else if(pready_o!=0 && psel_i!=0 && penable_i==0)next_state=S_SETUP;
					else next_state=S_IDLE;
				end
			endcase
		end
	end
endmodule
