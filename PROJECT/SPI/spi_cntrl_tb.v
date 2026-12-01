`include "spi_cntrl.v"
module tb;
parameter NUM_TXS=8;
parameter ADDR_WIDTH=8;
parameter DATA_WIDTH=8;
reg pclk_i,prst_i,pwrite_i,penable_i;
reg [ADDR_WIDTH-1:0]paddr_i;
reg [DATA_WIDTH-1:0]pwdata_i;
reg miso;
wire prdata_o,pready_o;
wire sck,mosi;
wire [ADDR_WIDTH-1:0]slv_s;
spi_cntrl dut(pclk_i,prst_i,paddr_i,pwrite_i,pwdata_i,prdata_o,penable_i,pready_o,sck,mosi,miso,slv_s);
always #5 pclk_i=!pclk_i;
integer i;

	initial begin
		pclk_i=0;
		proc_res();
		write_regA();
		#50;
		$finish;
	end

	task write_regA();begin
		for(i=0;i<NUM_TXS;i=i+1)begin
			@(posedge pclk_i);
			pwrite_i=1;
			pwdata_i=$random;
			paddr_i=i;
			penable_i=1;
			wait(pready_o==1);
		end
		for(i=0;i<NUM_TXS;i=i+1)begin
			@(posedge pclk_i);
			pwrite_i=1;
			pwdata_i=$random;
			paddr_i=i+8'h10;
			penable_i=1;
			wait(pready_o==1);
		end
		for(i=0;i<NUM_TXS;i=i+1)begin
			@(posedge pclk_i);
			pwrite_i=1;
			pwdata_i=1;
			paddr_i=8'h20;
			penable_i=1;
			wait(pready_o==1);
		end
			@(posedge pclk_i);
			pwrite_i=0;
			pwdata_i=0;
			penable_i=0;
			paddr_i=0;
		
	end
	endtask
	task proc_res();begin
		{pwrite_i,paddr_i,pwdata_i,penable_i,miso}=0;
		prst_i=1;
		@(posedge pclk_i);
		prst_i=0;
		miso=1;
		penable_i=1;
	end
	endtask
endmodule
