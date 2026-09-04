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
	wire signed [DW-1:0] rdata4, rdata5, rdata6, rdata7;
	reg signed [DW-1:0] rdatao;
	
	enum bit[3:0] {IDLE,ADDR,WAIT,DATA} state, nx_state;
	//reg [DW-1:0] prdata2, rdata3

	reg [3:0] ready;
	wire [7:0] cs;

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
	assign cs[0] = ((state == ADDR)&&(paddr[AW-1:AW-3]==0))? 1 : 0;
	assign cs[1] = ((state == ADDR)&&(paddr[AW-1:AW-3]==1))? 1 : 0;
	assign cs[2] = ((state == ADDR)&&(paddr[AW-1:AW-3]==2))? 1 : 0;
	assign cs[3] = ((state == ADDR)&&(paddr[AW-1:AW-3]==3))? 1 : 0;
	assign cs[4] = ((state == ADDR)&&(paddr[AW-1:AW-3]==4))? 1 : 0;
	assign cs[5] = ((state == ADDR)&&(paddr[AW-1:AW-3]==5))? 1 : 0;
	assign cs[6] = ((state == ADDR)&&(paddr[AW-1:AW-3]==6))? 1 : 0;
	assign cs[7] = ((state == ADDR)&&(paddr[AW-1:AW-3]==7))? 1 : 0;
	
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
	DFFRAM #(.AW(`AW-3),.DW(`DW)) ram_i00 (
`else
	DFFRAM ram_i00 (
`endif
		.pclk(pclk),
		.prst(prst),
		.cs(cs[0]),
		.pwrite(pwrite),
		.paddr(paddr[AW-4:0]),
		.pwdata(pwdata),
		.prdata(rdata0)
	);
	
`ifdef SIMULATION
	DFFRAM #(.AW(`AW-3),.DW(`DW)) ram_i01 (
`else
	DFFRAM ram_i01 (
`endif
		.pclk(pclk),
		.prst(prst),
		.cs(cs[1]),
		.pwrite(pwrite),
		.paddr(paddr[AW-4:0]),
		.pwdata(pwdata),
		.prdata(rdata1)
	);
	
`ifdef SIMULATION
	DFFRAM #(.AW(`AW-3),.DW(`DW)) ram_i02 (
`else
	DFFRAM ram_i02 (
`endif
		.pclk(pclk),
		.prst(prst),
		.cs(cs[2]),
		.pwrite(pwrite),
		.paddr(paddr[AW-4:0]),
		.pwdata(pwdata),
		.prdata(rdata2)
	);
	
`ifdef SIMULATION
	DFFRAM #(.AW(`AW-3),.DW(`DW)) ram_i03 (
`else
	DFFRAM ram_i03 (
`endif
		.pclk(pclk),
		.prst(prst),
		.cs(cs[3]),
		.pwrite(pwrite),
		.paddr(paddr[AW-4:0]),
		.pwdata(pwdata),
		.prdata(rdata3)
	);
	
`ifdef SIMULATION
	DFFRAM #(.AW(`AW-3),.DW(`DW)) ram_i04 (
`else
	DFFRAM ram_i04 (
`endif
		.pclk(pclk),
		.prst(prst),
		.cs(cs[4]),
		.pwrite(pwrite),
		.paddr(paddr[AW-4:0]),
		.pwdata(pwdata),
		.prdata(rdata4)
	);
	
`ifdef SIMULATION
	DFFRAM #(.AW(`AW-3),.DW(`DW)) ram_i05 (
`else
	DFFRAM ram_i05 (
`endif
		.pclk(pclk),
		.prst(prst),
		.cs(cs[5]),
		.pwrite(pwrite),
		.paddr(paddr[AW-4:0]),
		.pwdata(pwdata),
		.prdata(rdata5)
	);
	
`ifdef SIMULATION
	DFFRAM #(.AW(`AW-3),.DW(`DW)) ram_i06 (
`else
	DFFRAM ram_i06 (
`endif
		.pclk(pclk),
		.prst(prst),
		.cs(cs[6]),
		.pwrite(pwrite),
		.paddr(paddr[AW-4:0]),
		.pwdata(pwdata),
		.prdata(rdata6)
	);
	
`ifdef SIMULATION
	DFFRAM #(.AW(`AW-3),.DW(`DW)) ram_i07 (
`else
	DFFRAM ram_i07 (
`endif
		.pclk(pclk),
		.prst(prst),
		.cs(cs[7]),
		.pwrite(pwrite),
		.paddr(paddr[AW-4:0]),
		.pwdata(pwdata),
		.prdata(rdata7)
	);

	
	//always_comb 
	/* verilator lint_off CASEINCOMPLETE */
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
			case (paddr[AW-1:AW-3])
				3'b000: rdatao <= rdata0;
				3'b001: rdatao <= rdata1;
				3'b010: rdatao <= rdata2;
				3'b011: rdatao <= rdata3;
				3'b100: rdatao <= rdata4;
				3'b101: rdatao <= rdata5;
				3'b110: rdatao <= rdata6;
				3'b111: rdatao <= rdata7;
			endcase
	end
endmodule
