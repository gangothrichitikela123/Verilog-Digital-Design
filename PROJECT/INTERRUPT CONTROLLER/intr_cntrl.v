module intr_cntrl(pclk_i,pres_i,paddr_i,pwrite_i,pwdata_i,prdata_o,penable_i,pready_o,intr_to_serviced_i,intr_to_service_o,intr_valid_o,intr_active_i);
parameter PER_NUM=16;
parameter ADDR_WIDTH=$clog2(PER_NUM);
parameter DATA_WIDTH=$clog2(PER_NUM);
parameter PER_WIDTH=$clog2(PER_NUM);
parameter S_IDLE=3'b001;
parameter S_GOT_INTR_GIVEN_PROC=3'b010;
parameter S_WAITING_INTR_TO_SERVICE=3'b100;
input pclk_i,pres_i,pwrite_i,penable_i,intr_to_serviced_i;
input [DATA_WIDTH-1:0]pwdata_i;
input [ADDR_WIDTH-1:0]paddr_i;
input [PER_NUM-1:0]intr_active_i;
output reg pready_o,intr_valid_o;
output reg [DATA_WIDTH-1:0]prdata_o;
output reg [PER_WIDTH-1:0]intr_to_service_o;
integer i;
reg [PER_WIDTH-1:0]prio_regA[PER_NUM-1:0];
reg [2:0]state,next_state;
reg [PER_WIDTH-1:0]current_highest_value,current_highest_index;
reg first_match_f;

	always @(posedge pclk_i)begin
		if(pres_i==1)begin
			prdata_o=0;
			pready_o=0;
			intr_valid_o=0;
			intr_to_service_o=0;
			current_highest_value=0;
			current_highest_index=0;
			first_match_f=0;
			for(i=0;i<PER_NUM;i=i+1)begin
				prio_regA[i]=0;
			end
				state=S_IDLE;
				next_state=S_IDLE;
		end
		else begin
			if(penable_i==1)begin
				pready_o=1;
				if(pwrite_i==1)begin
					prio_regA[paddr_i]=pwdata_i;
				end
				else begin
					prdata_o=prio_regA[paddr_i];
				end
			end
			else begin
				pready_o=0;
			end
		end
	end
	always @(posedge pclk_i)begin
		if(pres_i==0)begin
			case(state)
				S_IDLE:begin
					if(intr_active_i!=0)begin
						next_state=S_GOT_INTR_GIVEN_PROC;
					end
					else begin
						next_state=S_IDLE;
					end
				end
				S_GOT_INTR_GIVEN_PROC:begin //find the highest priority peripheral among all active interrupts
					first_match_f=1;
					for(i=0;i<PER_NUM;i=i+1)begin
						if(intr_active_i[i]==1)begin
							if(first_match_f==1)begin
								first_match_f=0;
								current_highest_value=prio_regA[i];
								current_highest_index=i;
							end
							else begin
								if(prio_regA[i]>current_highest_value)begin
									current_highest_value=prio_regA[i];
									current_highest_index=i;
								end
							end
						end
					end
					intr_to_service_o=current_highest_index;
					intr_valid_o=1;
					next_state=S_WAITING_INTR_TO_SERVICE;
				end
				S_WAITING_INTR_TO_SERVICE:begin
					if(intr_to_serviced_i==1)begin
						current_highest_value=0;
						intr_to_service_o=0;
						intr_valid_o=0;
						if(intr_active_i!=0)begin
							next_state=S_GOT_INTR_GIVEN_PROC;
							first_match_f=1;
						end
						else begin
							next_state=S_IDLE;
						end
					end
					else begin
						next_state=S_WAITING_INTR_TO_SERVICE;
					end
				end
			endcase
		end
	end
	always @(next_state)begin
		state=next_state;
	end
endmodule
