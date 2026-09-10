library ieee;
    use ieee.std_logic_1164.all;
    use ieee.numeric_std.all;

library vunit_lib;
    use vunit_lib.axi_lite_master_pkg.all;
    context vunit_lib.vunit_context;
    context vunit_lib.vc_context;

use work.simple_regblock_pkg.all;


entity tb_simple is
    generic (
        runner_cfg : string := runner_cfg_default
    );
end entity tb_simple;

architecture sim of tb_simple is

    constant axil_bus       : bus_master_t := new_bus(data_length => 32, address_length => ADDR_WIDTH);

    signal clk              : std_logic := '0';
    signal resetn           : std_logic := '0';
    signal s_axi_ArAddr     : std_logic_vector(ADDR_WIDTH - 1 downto 0);
    signal s_axi_ArValid    : std_logic;
    signal s_axi_ArReady    : std_logic;
    signal s_axi_AwAddr     : std_logic_vector(ADDR_WIDTH - 1 downto 0);
    signal s_axi_AwValid    : std_logic;
    signal s_axi_AwReady    : std_logic;
    signal s_axi_WData      : std_logic_vector(31 downto 0);
    signal s_axi_WStrb      : std_logic_vector(3 downto 0);
    signal s_axi_WValid     : std_logic;
    signal s_axi_WReady     : std_logic;
    signal s_axi_BResp      : std_logic_vector(1 downto 0);
    signal s_axi_BValid     : std_logic;
    signal s_axi_BReady     : std_logic;
    signal s_axi_RData      : std_logic_vector(31 downto 0);
    signal s_axi_RResp      : std_logic_vector(1 downto 0);
    signal s_axi_RValid     : std_logic;
    signal s_axi_RReady     : std_logic;

    signal Addr             : std_logic_vector(ADDR_WIDTH - 1 downto 0);
    signal wr_en            : std_logic;
    signal wr_strb          : std_logic_vector(3 downto 0);
    signal wr_data          : std_logic_vector(31 downto 0);
    signal rd_en            : std_logic;
    signal rd_data          : std_logic_vector(31 downto 0) := (others => '0');
    signal rd_valid         : std_logic := '0';

    signal fifo_full_i      : std_logic_vector(0 downto 0);
    signal fifo_empty_i     : std_logic_vector(0 downto 0);
    signal fifo_prog_full_o : std_logic_vector(15 downto 0);

    signal interrupts_test_ir_i     : std_logic_vector(0 downto 0);
    signal interrupts_test_ir_we_i  : std_logic; -- HW Write Strobe (overrides SW)

    constant UUID           : std_logic_vector(15 downto 0) := x"BA5E";

begin

    --------------------------------------------------------------------------------
    -- Test Harness
    --------------------------------------------------------------------------------

    clk <= not clk after 5 ns;

    i_axi_m_lite : entity vunit_lib.axi_lite_master
    generic map (
        bus_handle => axil_bus
    )
    port map (
        aclk    => clk,
        arready => s_axi_ArReady,
        arvalid => s_axi_ArValid,
        araddr  => s_axi_ArAddr,
        rready  => s_axi_RReady,
        rvalid  => s_axi_RValid,
        rdata   => s_axi_RData,
        rresp   => s_axi_RResp,
        awready => s_axi_AwReady,
        awvalid => s_axi_AwValid,
        awaddr  => s_axi_AwAddr,
        wready  => s_axi_WReady,
        wvalid  => s_axi_WValid,
        wdata   => s_axi_WData,
        wstrb   => s_axi_WStrb,
        bvalid  => s_axi_BValid,
        bready  => s_axi_BReady,
        bresp   => s_axi_BResp
    );

    i_s_axil : entity work.olo_axi_lite_slave
    generic map(
        AxiAddrWidth_g      => ADDR_WIDTH,
        AxiDataWidth_g      => 32,
        ReadTimeoutClks_g   => 16
    )
    port map(
        Clk                 => clk,
        Rst                 => not resetn,
        S_AxiLite_ArAddr    => s_axi_ArAddr,
        S_AxiLite_ArValid   => s_axi_ArValid,
        S_AxiLite_ArReady   => s_axi_ArReady,
        S_AxiLite_AwAddr    => s_axi_AwAddr,
        S_AxiLite_AwValid   => s_axi_AwValid,
        S_AxiLite_AwReady   => s_axi_AwReady,
        S_AxiLite_WData     => s_axi_WData,
        S_AxiLite_WStrb     => s_axi_WStrb,
        S_AxiLite_WValid    => s_axi_WValid,
        S_AxiLite_WReady    => s_axi_WReady,
        S_AxiLite_BResp     => s_axi_BResp,
        S_AxiLite_BValid    => s_axi_BValid,
        S_AxiLite_BReady    => s_axi_BReady,
        S_AxiLite_RData     => s_axi_RData,
        S_AxiLite_RResp     => s_axi_RResp,
        S_AxiLite_RValid    => s_axi_RValid,
        S_AxiLite_RReady    => s_axi_RReady,
        Rb_Addr             => addr,
        Rb_Wr               => wr_en,
        Rb_ByteEna          => wr_strb,
        Rb_WrData           => wr_data,
        Rb_Rd               => rd_en,
        Rb_RdData           => rd_data,
        Rb_RdValid          => rd_valid
    );

    uut : entity work.simple_regblock
    port map (
        Clk                         => clk,
        Rst                         => not resetn,
        fifo_full_i                 => fifo_full_i,
        fifo_empty_i                => fifo_empty_i,
        fifo_prog_full_o            => fifo_prog_full_o,
        interrupts_test_ir_i        => interrupts_test_ir_i,
        interrupts_test_ir_we_i     => interrupts_test_ir_we_i,
        uuid_uuid_i                 => UUID,
        addr                        => addr,
        wr_en                       => wr_en,
        wr_strb                     => wr_strb,
        wr_data                     => wr_data,
        rd_en                       => rd_en,
        rd_data                     => rd_data,
        rd_valid                    => rd_valid
    );

    --------------------------------------------------------------------------------
    -- Test Sequences
    --------------------------------------------------------------------------------

    test_runner_watchdog(runner, 1 ms);

    p_stim : process
            variable reg_val : std_logic_vector(31 downto 0);
    begin
        test_runner_setup(runner, runner_cfg);

        while test_suite loop
            -- reset
            reg_val := (others => '0');
            resetn <= '0';
            wait until rising_edge(clk);
            resetn <= '1';
            wait until rising_edge(clk);

            if run("scratchpad") then
                -- Check scratchpad reset value
                check_axi_lite(net, axil_bus, SIMPLE_SCRATCH_OFFSET, expected => SIMPLE_SCRATCH_PAD_RESET, msg => "Scratchpad register reset value not as expected!");
                wait_until_idle(net, axil_bus);
                write_axi_lite(net, axil_bus, SIMPLE_SCRATCH_OFFSET, x"0123cafe");
                wait_until_idle(net, axil_bus);
                check_axi_lite(net, axil_bus, SIMPLE_SCRATCH_OFFSET, expected => x"0123cafe", msg => "Scratchpad register value not as expected after write!");
            end if;

            if run("scratchpad_byte_strobes") then
                -- Write a known pattern, then update only byte 0 without disturbing the upper 24 bits.
                write_axi_lite(net, axil_bus, SIMPLE_SCRATCH_OFFSET, x"ABCDEF01");
                wait_until_idle(net, axil_bus);

                write_axi_lite(net, axil_bus, SIMPLE_SCRATCH_OFFSET, x"01234567", byte_enable => "0001");
                wait_until_idle(net, axil_bus);

                check_axi_lite(net, axil_bus, SIMPLE_SCRATCH_OFFSET, expected => x"ABCDEF67", msg => "Scratchpad register value not as expected after byte-strobe write!");
            end if;

            if run("fifo") then
                fifo_full_i <= "0";
                fifo_empty_i <= "0";
                -- FIFO full and empty are read-only
                check_axi_lite(net, axil_bus, SIMPLE_FIFO_OFFSET, expected => x"00000000", msg => "FIFO full and empty flags not preserved as read-only!");

                -- Write and check that they are still 0, since they are read-only
                reg_val := (others => '0');
                reg_val(SIMPLE_FIFO_FULL_OFFSET) := '1';
                reg_val(SIMPLE_FIFO_EMPTY_OFFSET) := '1';
                write_axi_lite(net, axil_bus, SIMPLE_FIFO_OFFSET, reg_val);
                wait_until_idle(net, axil_bus);
                check_axi_lite(net, axil_bus, SIMPLE_FIFO_OFFSET, expected => x"00000000", msg => "FIFO full and empty flags not preserved as read-only!");
                wait_until_idle(net, axil_bus);

                -- Set empty and check that it is reflected in the register
                fifo_empty_i <= "1";
                reg_val := (others => '0');
                reg_val(SIMPLE_FIFO_EMPTY_OFFSET) := '1';
                check_axi_lite(net, axil_bus, SIMPLE_FIFO_OFFSET, expected => reg_val, msg => "FIFO empty flag not reflected correctly!");
            end if;

            if run("fifo_read_cleanup") then
                fifo_full_i <= "1";
                fifo_empty_i <= "0";
                wait until rising_edge(clk);
                check_axi_lite(net, axil_bus, SIMPLE_FIFO_OFFSET, expected => x"00000001", msg => "FIFO full flag should reflect hardware status without stale bits!");

                fifo_full_i <= "0";
                fifo_empty_i <= "1";
                wait until rising_edge(clk);
                check_axi_lite(net, axil_bus, SIMPLE_FIFO_OFFSET, expected => x"00000002", msg => "FIFO empty readback must not keep stale full-bit state!");

                fifo_full_i <= "0";
                fifo_empty_i <= "0";
                wait until rising_edge(clk);
            end if;

            if run("uuid") then
                reg_val(31 downto 16) := (others => '0');
                reg_val(15 downto 0 ) := UUID;
                check_axi_lite(net, axil_bus, SIMPLE_UUID_OFFSET, expected => reg_val, msg => "UUID register value not as expected!");

                -- Write a value to the read-only UUID register and check its not overwritten
                write_axi_lite(net, axil_bus, SIMPLE_UUID_OFFSET, x"1234ABCD");
                check_axi_lite(net, axil_bus, SIMPLE_UUID_OFFSET, expected => reg_val, msg => "UUID register value not as expected after write!");
            end if;

            if run("interrupts") then
                -- Testing: Write 1 to clear!
                -- After reset, the interrupts register should be 0
                check_axi_lite(net, axil_bus, SIMPLE_INTERRUPTS_OFFSET, expected => "00000000", msg => "Initial value of interrupts register not zero!");
                -- So writing a 1 to it should not do anything and reg should stay at 0.
                reg_val(SIMPLE_INTERRUPTS_TEST_IR_OFFSET) := '1';
                write_axi_lite(net, axil_bus, SIMPLE_INTERRUPTS_OFFSET, reg_val);
                wait_until_idle(net, axil_bus);
                check_axi_lite(net, axil_bus, SIMPLE_INTERRUPTS_OFFSET, expected => "00000000", msg => "W1C did not preserve initial value!");
                -- Now set the register value to 1 from within
                wait until rising_edge(clk);
                interrupts_test_ir_we_i <= '1';
                interrupts_test_ir_i <= "1";
                wait until rising_edge(clk);
                interrupts_test_ir_we_i <= '0';
                wait until rising_edge(clk);
                check_axi_lite(net, axil_bus, SIMPLE_INTERRUPTS_OFFSET, expected => "00000001", msg => "SIMPLE_INTERRUPTS_OFFSET not set!");
                -- Writing a 0 to the register should not clear it
                write_axi_lite(net, axil_bus, SIMPLE_INTERRUPTS_OFFSET, x"00000000");
                wait_until_idle(net, axil_bus);
                check_axi_lite(net, axil_bus, SIMPLE_INTERRUPTS_OFFSET, expected => "00000001", msg => "WCLR did not preserve!");
                -- Writing a 1 to the register should clear it
                write_axi_lite(net, axil_bus, SIMPLE_INTERRUPTS_OFFSET, x"00000001");
                wait_until_idle(net, axil_bus);
                check_axi_lite(net, axil_bus, SIMPLE_INTERRUPTS_OFFSET, expected => "00000000", msg => "WCLR did not clear!");
            end if;

        end loop;
        test_runner_cleanup(runner);
    end process;
end;
