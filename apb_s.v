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
	output reg signed [DW-1:0] prdata;
	wire signed [DW-1:0] rdata;
	
	enum bit[3:0] {IDLE,ADDR,WAIT,DATA} state, nx_state;
	//reg [DW-1:0] prdata[2], rdata[3]

	reg [3:0] ready;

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

	always @(posedge pclk or posedge prst)
	begin
		if (prst) begin
			prdata <= 0;
		end else begin
			prdata <= rdata;
		end
	end

	sky130_sram_256byte_1w1r_8x256_8 mem_i0 (
			.clk0(pclk),
			.csb0(~pwrite),
			.addr0(paddr),
			.din0(pwdata[7:0]),
			.clk1(pclk),
			.csb1(1'b0),
			.addr1(paddr),
			.dout1(rdata[7:0])
		);
		
	sky130_sram_256byte_1w1r_8x256_8 mem_i1 (
			.clk0(pclk),
			.csb0(~pwrite),
			.addr0(paddr),
			.din0(pwdata[15:8]),
			.clk1(pclk),
			.csb1(1'b0),
			.addr1(paddr),
			.dout1(rdata[15:8])
		);
		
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
	
endmodule
