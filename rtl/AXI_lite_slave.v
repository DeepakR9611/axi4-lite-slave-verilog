`timescale 1ns / 1ps

module AXII_LITE_SLAVE #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 32
    )(
    input ACLK,
    input ARESETn,
    
    //WRITE ADDRESS CHANNEL PORTS
    
    input [ADDR_WIDTH-1:0] AWADDR,
    input AWVALID,
    
    output reg AWREADY,
    
    
    //WRITE DATA CHANNEL PORTS
    
    input [DATA_WIDTH-1:0] WDATA,
    input [DATA_WIDTH/8-1:0] WSTRB,
    input WVALID,
    
    output reg WREADY,
    
    //WRITE RESPONSE CHANNEL PORTS
    
    input  BREADY,
   
    output reg [1:0] BRESP,
    output reg BVALID,
    
    //READ ADDRESS CHANNEL PORTS
    
    input [ADDR_WIDTH-1:0] ARADDR,
    input ARVALID,
    
    output reg ARREADY,
    
    //READ DATA CHANNEL PORTS
    
    input RREADY,
    
    output reg [DATA_WIDTH-1:0] RDATA,
    output reg [1:0] RRESP,
    output reg RVALID
        
    
);

    reg [DATA_WIDTH-1:0] data_reg;
    reg [DATA_WIDTH-1:0] status_reg;
    reg [DATA_WIDTH-1:0] control_reg;
    reg [DATA_WIDTH-1:0] baud_reg;
    
    reg [ADDR_WIDTH-1:0] stored_awaddr;
    reg [DATA_WIDTH-1:0] stored_wdata;
    reg [(DATA_WIDTH/8)-1:0] stored_wstrb;
    
    reg aw_received;
    reg w_received;
    
    reg [ADDR_WIDTH-1:0] stored_araddr;
    reg ar_received;
    
    localparam OKAY = 2'b00;
    localparam DECERR = 2'b11;
    
    localparam REG_DATA    = 2'b00;
    localparam REG_STATUS  = 2'b01;
    localparam REG_CONTROL = 2'b10;
    localparam REG_BAUD    = 2'b11;

/*    always @(posedge ACLK) begin
        if(!ARESETn) begin
            AWREADY       <= 1'b1;
            aw_received   <= 1'b0;
            stored_awaddr <= {ADDR_WIDTH{1'b0}};
        end
        else begin
            if(AWVALID && AWREADY) begin
                stored_awaddr <= AWADDR;
                aw_received   <= 1'b1;
                AWREADY       <= 1'b0;
            end
        end    
    end
    
    always @(posedge ACLK) begin
        if(!ARESETn) begin
            WREADY       <= 1'b1;
            w_received   <= 1'b0;
            stored_wdata <= {DATA_WIDTH{1'b0}};
            stored_wstrb <= 4'b0000;
        end 
        else begin
            if(WVALID && WREADY) begin
                stored_wdata <= WDATA;
                stored_wstrb <= WSTRB;
                WREADY       <= 1'b0;
                w_received   <= 1'b1;
            end
        end
    end
   
   always @(posedge ACLK) begin
        if(!ARESETn) begin
            BVALID <= 1'b0;
            BRESP  <= 2'b00;
        end
        else begin
            if (w_received && aw_received && !BVALID) begin
                 BVALID <= 1'b1;
                 BRESP <= 2'b00;
            end
            
            if (BVALID && BREADY) begin
                BVALID <= 1'b0;
            end
        end    
   end   */
   
always @(posedge ACLK) begin
        if(!ARESETn) begin
            AWREADY       <= 1'b1;
            aw_received   <= 1'b0;
            stored_awaddr <= {ADDR_WIDTH{1'b0}};
            
            WREADY       <= 1'b1;
            w_received   <= 1'b0;
            stored_wdata <= {DATA_WIDTH{1'b0}};
            stored_wstrb <= {(DATA_WIDTH/8){1'b0}};
            
            BVALID <= 1'b0;
            BRESP  <= OKAY;
            data_reg    <= {DATA_WIDTH{1'b0}};
            status_reg  <= {DATA_WIDTH{1'b0}};
            control_reg <= {DATA_WIDTH{1'b0}};
            baud_reg    <= {DATA_WIDTH{1'b0}};
            
        end
        else begin
        if(AWVALID && AWREADY) begin
                stored_awaddr <= AWADDR;
                aw_received   <= 1'b1;
                AWREADY       <= 1'b0;
        end
        
        if(WVALID && WREADY) begin
                stored_wdata <= WDATA;
                stored_wstrb <= WSTRB;
                WREADY       <= 1'b0;
                w_received   <= 1'b1;
            end
        
        if (w_received && aw_received && !BVALID) begin
                 
                 case(stored_awaddr[3:2])
                    REG_DATA: begin
                    if (stored_wstrb[0])
                        data_reg[7:0] <= stored_wdata[7:0];

                     if (stored_wstrb[1])
                        data_reg[15:8] <= stored_wdata[15:8];

                     if (stored_wstrb[2])
                        data_reg[23:16] <= stored_wdata[23:16];

                     if (stored_wstrb[3])
                           data_reg[31:24] <= stored_wdata[31:24];
                           
                        BRESP <= OKAY;
                        
                    end
                    
                    REG_STATUS: begin
                        if (stored_wstrb[0])
                            status_reg[7:0] <= stored_wdata[7:0];

                        if (stored_wstrb[1])
                            status_reg[15:8] <= stored_wdata[15:8];

                        if (stored_wstrb[2])
                            status_reg[23:16] <= stored_wdata[23:16];

                        if (stored_wstrb[3])
                             status_reg[31:24] <= stored_wdata[31:24];
                             
                        BRESP <= OKAY;
                    end
                    
                    REG_CONTROL: begin
                         if (stored_wstrb[0])
                              control_reg[7:0] <= stored_wdata[7:0];

                         if (stored_wstrb[1])
                              control_reg[15:8] <= stored_wdata[15:8];

                         if (stored_wstrb[2])
                              control_reg[23:16] <= stored_wdata[23:16];

                         if (stored_wstrb[3])
                              control_reg[31:24] <= stored_wdata[31:24];

                        BRESP <= OKAY;
                    end
                    
                    REG_BAUD: begin
                          if (stored_wstrb[0])
                             baud_reg[7:0] <= stored_wdata[7:0];

                          if (stored_wstrb[1])
                             baud_reg[15:8] <= stored_wdata[15:8];

                          if (stored_wstrb[2])
                             baud_reg[23:16] <= stored_wdata[23:16];

                          if (stored_wstrb[3])
                             baud_reg[31:24] <= stored_wdata[31:24];
                        BRESP <= OKAY;
                    end
                    
                    default: begin
                        BRESP <= DECERR;
                    end
                   
                 endcase
                 
              BVALID <= 1'b1;
        end
        
        if (BVALID && BREADY) begin
            BVALID      <= 1'b0;
            AWREADY     <= 1'b1;
            WREADY      <= 1'b1;
            aw_received <= 1'b0;
            w_received  <= 1'b0;
        end
   end
end
    
    // READDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD

always@(posedge ACLK) begin
    if(!ARESETn) begin
        ARREADY <= 1'b1;
        stored_araddr <= {ADDR_WIDTH{1'b0}};
        ar_received   <= 1'b0;   
        
        RVALID <= 1'b0;
        RRESP <= OKAY;
        RDATA <= {DATA_WIDTH{1'b0}};
    end
    else begin
    
       if(ARVALID && ARREADY) begin
            stored_araddr <= ARADDR;
            ar_received <= 1'b1;
            ARREADY <= 1'b0;
       end
    
    
    if(ar_received && !RVALID) begin
    
        
        case(stored_araddr[3:2])
            REG_DATA : begin
                RDATA <= data_reg;
                RRESP <= OKAY;
            end
            
            REG_STATUS : begin
                RDATA <= status_reg;
                RRESP <= OKAY;
            end
            
            REG_CONTROL : begin
                RDATA <= control_reg;
                RRESP <= OKAY;
            end
            
            REG_BAUD : begin
                RDATA <= baud_reg;
                RRESP <= OKAY;
            end
            
            default : begin
                 RRESP <= DECERR;
                RDATA <={DATA_WIDTH{1'b0}};
            end
            
           
        endcase
        
        RVALID <= 1'b1;

        
    end
    
    if(RVALID && RREADY) begin
        RVALID      <= 1'b0;
        ARREADY     <= 1'b1;
        ar_received <= 1'b0;
    end
   end
   
end




endmodule























