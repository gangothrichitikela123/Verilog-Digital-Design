`include "intr_cntrl.v"
module tb;
parameter PER_NUM=16;
parameter ADDR_WIDTH=$clog2(PER_NUM);
parameter DATA_WIDTH=$clog2(PER_NUM);
parameter PER_WIDTH=$clog2(PER_NUM);
 reg pclk_i,pres_i,pwrite_i,penable_i,intr_to_serviced_i;
 reg [DATA_WIDTH-1:0]pwdata_i;
 reg [ADDR_WIDTH-1:0]paddr_i;
 reg [PER_NUM-1:0]intr_active_i;
 wire pready_o,intr_valid_o;
 wire [DATA_WIDTH-1:0]prdata_o;
 wire [PER_WIDTH-1:0]intr_to_service_o;
  intr_cntrl #(.PER_NUM(PER_NUM),.ADDR_WIDTH(ADDR_WIDTH),.DATA_WIDTH(DATA_WIDTH),.PER_WIDTH(PER_WIDTH))dut(pclk_i,pres_i,paddr_i,pwrite_i,pwdata_i,prdata_o,penable_i,pready_o,intr_to_serviced_i,intr_to_service_o,intr_valid_o,intr_active_i);
reg [(8*25)-1:0]test_name;
integer i,j,k;
reg exist_flag;
reg num;
initial begin
	pclk_i=0;
	forever #5 pclk_i=~pclk_i;
end
initial begin
$value$plusargs("test_name=%0s",test_name);
proc_res();
case(test_name)
	"highest_to_highest_prio":begin
		proc_write_hhp();
	end
	"lowest_to_highest_prio":begin
		proc_write_lhp();
	end
	"random_prio":begin
		rand_prio();
	end
endcase
	intr_active_i=$random;
	#800;
	$finish;
end
always @(posedge intr_valid_o)begin
	#30;
	intr_active_i[intr_to_service_o]=0;
	intr_to_serviced_i=1;
	@(posedge pclk_i);
	intr_to_serviced_i=0;
end
task proc_res();begin
	pres_i=1;
	pwrite_i=0;
	pwdata_i=0;
	penable_i=0;
	paddr_i=0;
	intr_to_serviced_i=0;
	intr_active_i=0;
	@(posedge pclk_i);
	pres_i=0;
	penable_i=1;
end
endtask
task proc_write_hhp();begin
	for(i=0;i<PER_NUM;i=i+1)begin
		@(posedge pclk_i);
		paddr_i=i;
		pwdata_i=i;
		pwrite_i=1;
		penable_i=1;
		wait(pready_o==1);
	end
		@(posedge pclk_i);
		penable_i=0;
end
endtask
task proc_write_lhp();begin
	for(i=0;i<PER_NUM;i=i+1)begin
		@(posedge pclk_i);
		paddr_i=i;
		pwdata_i=PER_NUM-1-i;
		pwrite_i=1;
		penable_i=1;
		wait(pready_o==1);
	end
		@(posedge pclk_i);
		penable_i=0;
end
endtask
task rand_prio();
 	integer intA[PER_NUM-1:0],i,j,k,num;
	reg exist_flag;
	begin
	for(j=0;j<16;)begin
		num=$urandom_range(0,15);
		exist_flag=0;
		for(k=0;k<j;k=k+1)begin
			if(intA[k]==num)begin
				exist_flag=1;
				k=j;
			end
		end
		if(exist_flag==0)begin
			intA[j]=num;
			j=j+1;
		end
	end
	$display("intA=%p",intA);
	
	for(i=0;i<PER_NUM;i=i+1)begin
		@(posedge pclk_i);
		paddr_i=i;
		pwrite_i=1;
		pwdata_i=intA[i];
		penable_i=1;
		wait(pready_o==1);
	end
		@(posedge pclk_i);
		penable_i=0;
	
end
endtask
endmodule
