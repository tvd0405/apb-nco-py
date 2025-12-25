module DFFRAM 
	#( parameter 	AW = `AW,
				DW = `DW)
	(
	pclk,
	prst,
	cs,
	pwrite,
	paddr,
	pwdata,
	prdata);

	input pclk;
	input prst;
	input cs;
	input pwrite; 
	input [AW-1:0] paddr;
	input signed [DW-1:0] pwdata;
	output signed [DW-1:0] prdata;
	`ifdef SIMULATION
	reg cs_reg;
	reg write_reg; 
	reg [AW-1:0] addr_reg;
	reg signed [DW-1:0] rdata;
	reg signed [DW-1:0] mem [0:2**AW-1];
	
	assign prdata = rdata;

	always @(negedge pclk or posedge prst)
	begin
		if (prst) begin
			addr_reg <= 0;
			write_reg <= 0;
			cs_reg <= 0;
		end else begin
			addr_reg <= paddr;
			write_reg <= pwrite;
			cs_reg <= cs;
			if (cs_reg)
				if (write_reg)
					mem[addr_reg] <= pwdata;
		end
	end
	always @(posedge pclk or posedge prst)
	begin
		if (prst) begin
			rdata <= 0;
		end else begin
			if (cs_reg)
				if (!write_reg)
					rdata <= mem[paddr];
		end
	end
	`endif
endmodule