module apb_s #(
	parameter 	AW = `AW,
				DW = `DW,
				W  = `WS)
(
	pclk,
	prst,
	psel,
	pwrite,
	penable,
	pready,
	paddr,
	pwdata,
	prdata);


	input pclk;
	input prst;
	input psel; 
	input pwrite; 
	input penable;
	output reg pready;
	input [AW-1:0] paddr;
	input signed [DW-1:0] pwdata;
	output signed [DW-1:0] prdata;
	wire signed [DW-1:0] rdata0, rdata1, rdata2, rdata3;
	reg signed [DW-1:0] rdatao;
	
	enum bit[3:0] {IDLE,ADDR,WAIT,DATA} state, nx_state;
	//reg [DW-1:0] prdata2, rdata3

	reg [3:0] ready;
	wire cs0, cs1, cs2, cs3;

	/*
	sky130_sram_16byte_1r1w_wrapper 
		#(.DATA_WIDTH(DW),
		  .ADDR_WIDTH(AW),
		  .DELAY(3),
		  .T_HOLD(1))
		mem (
		.clk0(pclk),
		.csb0(!wen),
		.addr0(paddr),
		.din0(pwdata),
		.clk1(pclk),
		.csb1(!ren),
		.addr1(paddr),
		.dout1(prdata)
	);

	sky130_sram_1r1w_8x16_8_wrapper mem (
		.clk(pclk),
		.wdata(pwdata),
		.wen(wen),
		.write_pointer(paddr),
		.rdata(prdata),
		.ren(ren),
		.read_pointer(paddr)
	);*/

	assign pready = (W>0 && !pwrite)? ready[W-1]:1'b1;
	assign cs0 = ((state == ADDR)&&(paddr[7:6]==0))? 1 : 0;
	assign cs1 = ((state == ADDR)&&(paddr[7:6]==1))? 1 : 0;
	assign cs2 = ((state == ADDR)&&(paddr[7:6]==2))? 1 : 0;
	assign cs3 = ((state == ADDR)&&(paddr[7:6]==3))? 1 : 0;
	
	assign prdata = rdatao;

	always @(posedge pclk or negedge penable)
	begin
		if (!penable)
			ready = 4'b0000;
		else begin
			ready[3] = ready[2];
			ready[2] = ready[1];
			ready[1] = ready[0];
			ready[0] = 1'b1;
		end
	end

	always @(posedge pclk or posedge prst)
	begin
		if (prst) begin
			state <= IDLE;
		end else begin
			state <= nx_state;
		end
	end

`ifdef SIMULATION
	DFFRAM #(.AW(`AW-2),.DW(`DW)) ram_i00 (
`else
	DFFRAM ram_i00 (
`endif
		.pclk(pclk),
		.prst(prst),
		.cs(cs0),
		.pwrite(pwrite),
		.paddr(paddr[5:0]),
		.pwdata(pwdata),
		.prdata(rdata0)
	);
	
`ifdef SIMULATION
	DFFRAM #(.AW(`AW-2),.DW(`DW)) ram_i01 (
`else
	DFFRAM ram_i01 (
`endif
		.pclk(pclk),
		.prst(prst),
		.cs(cs1),
		.pwrite(pwrite),
		.paddr(paddr[5:0]),
		.pwdata(pwdata),
		.prdata(rdata1)
	);
	
`ifdef SIMULATION
	DFFRAM #(.AW(`AW-2),.DW(`DW)) ram_i02 (
`else
	DFFRAM ram_i02 (
`endif
		.pclk(pclk),
		.prst(prst),
		.cs(cs2),
		.pwrite(pwrite),
		.paddr(paddr[5:0]),
		.pwdata(pwdata),
		.prdata(rdata2)
	);
	
`ifdef SIMULATION
	DFFRAM #(.AW(`AW-2),.DW(`DW)) ram_i03 (
`else
	DFFRAM ram_i03 (
`endif
		.pclk(pclk),
		.prst(prst),
		.cs(cs3),
		.pwrite(pwrite),
		.paddr(paddr[5:0]),
		.pwdata(pwdata),
		.prdata(rdata3)
	);
	
//`ifdef SIMULATION
//	DFFRAM #(.AW(`AW-1),.DW(`DW)) ram_i10 (
//`else
//	DFFRAM ram_i10 (
//`endif
//		.pclk(pclk),
//		.prst(prst),
//		.cs(cs1),
//		.pwrite(pwrite),
//		.paddr(paddr[6:0]),
//		.pwdata(pwdata[3:0]),
//		.prdata(rdata1[3:0])
//	);
//	
//`ifdef SIMULATION
//	DFFRAM #(.AW(`AW-1),.DW(`DW)) ram_i11 (
//`else
//	DFFRAM ram_i11 (
//`endif
//		.pclk(pclk),
//		.prst(prst),
//		.cs(cs1),
//		.pwrite(pwrite),
//		.paddr(paddr[6:0]),
//		.pwdata(pwdata[7:4]),
//		.prdata(rdata1[7:4])
//	);
//	
//`ifdef SIMULATION
//	DFFRAM #(.AW(`AW-1),.DW(`DW)) ram_i12 (
//`else
//	DFFRAM ram_i12 (
//`endif
//		.pclk(pclk),
//		.prst(prst),
//		.cs(cs1),
//		.pwrite(pwrite),
//		.paddr(paddr[6:0]),
//		.pwdata(pwdata[11:8]),
//		.prdata(rdata1[11:8])
//	);
//	
//`ifdef SIMULATION
//	DFFRAM #(.AW(`AW-1),.DW(`DW)) ram_i13 (
//`else
//	DFFRAM ram_i13 (
//`endif
//		.pclk(pclk),
//		.prst(prst),
//		.cs(cs1),
//		.pwrite(pwrite),
//		.paddr(paddr[6:0]),
//		.pwdata(pwdata[15:12]),
//		.prdata(rdata1[15:12])
//	);
	
	//always_comb 
	always @*
	begin
		nx_state = IDLE;
		case (state)
			IDLE: begin
				if (psel) 
					nx_state = ADDR;
				else
					nx_state = state;
			end
			ADDR: begin
				if (penable && pready)
					nx_state = DATA;
				else
					nx_state = state;
			end
			DATA: begin
				if (psel)
                    nx_state = ADDR;
				else
					nx_state = IDLE;
			end
		endcase
	end
	
	always @(posedge pclk or posedge prst)
	begin
		if (prst)
			rdatao <= 0;
		else
			case (paddr[7:6])
				2'b00: rdatao <= rdata0;
				2'b01: rdatao <= rdata1;
				2'b10: rdatao <= rdata2;
				2'b11: rdatao <= rdata3;
			endcase
	end
endmodule
