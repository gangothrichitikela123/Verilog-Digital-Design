module spi_cntrl(pclk_i,prst_i,paddr_i,pwrite_i,pwdata_i,prdata_o,penable_i,pready_o,sck,mosi,miso,slv_s);
parameter NUM_TXS=8;
parameter ADDR_WIDTH=8;
parameter DATA_WIDTH=8;
input pclk_i,prst_i,pwrite_i,penable_i;
input [ADDR_WIDTH-1:0]paddr_i;
input [DATA_WIDTH-1:0]pwdata_i;
input miso;
output reg prdata_o,pready_o;
output reg sck,mosi;
output reg [ADDR_WIDTH-1:0]slv_s;
reg [ADDR_WIDTH-1:0]addr_regA[NUM_TXS-1:0];
reg [DATA_WIDTH-1:0]data_regA[NUM_TXS-1:0];
reg [DATA_WIDTH-1:0]cntrl_reg;
integer i;
	always @(posedge pclk_i)begin
		if(prst_i==1)begin
			pready_o=0;
			prdata_o=0;
			sck=1;
			mosi=1;
			slv_s=0;
			cntrl_reg=0;
			for(i=0;i<NUM_TXS;i=i+1)begin
				addr_regA[i]=0;
				data_regA[i]=0;
			end
		end
		else begin
			if(penable_i==1)begin
				pready_o=1;
				if(pwrite_i==1)begin
					if(paddr_i>=0 && paddr_i<=7)addr_regA[paddr_i]=pwdata_i;
						else if(paddr_i>=8'h10 && paddr_i<=8'h17)data_regA[paddr_i-8'h10]=pwdata_i;
							else if(paddr_i==8'h20)cntrl_reg=pwdata_i;	
								else cntrl_reg=0;
				end
				else begin
					if(paddr_i>=0 && paddr_i<=7)prdata_o=addr_regA[paddr_i];
						else if(paddr_i>=8'h10 && paddr_i<=8'h17)prdata_o=data_regA[paddr_i-8'h10];
							else if(paddr_i==8'h20)prdata_o=cntrl_reg;
								else cntrl_reg=0;
				end
			end
			else pready_o=0;
		end
	end
endmodule
