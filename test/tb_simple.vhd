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
    signal Wr               : std_logic;
    signal ByteEna          : std_logic_vector(3 downto 0);
    signal WrData           : std_logic_vector(31 downto 0);
    signal Rd               : std_logic;
    signal RdData           : std_logic_vector(31 downto 0) := (others => '0');
    signal RdValid          : std_logic := '0';

    signal scratchpad_pad_o : std_logic_vector(15 downto 0);
    signal fifo_full_i      : std_logic_vector(0 downto 0);
    signal fifo_empty_i     : std_logic_vector(0 downto 0);
    signal fifo_prog_full_o : std_logic_vector(15 downto 0);
    signal uuid_uuid_o      : std_logic_vector(15 downto 0);
    signal uuid_uuid_i      : std_logic_vector(15 downto 0);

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
        Rb_Addr             => Addr,
        Rb_Wr               => Wr,
        Rb_ByteEna          => ByteEna,
        Rb_WrData           => WrData,
        Rb_Rd               => Rd,
        Rb_RdData           => RdData,
        Rb_RdValid          => RdValid
    );

    uut : entity work.simple_regblock
    port map (
        Clk => clk,
        Rst => not resetn,

        scratchpad_pad_o => scratchpad_pad_o,
        fifo_full_i => fifo_full_i,
        fifo_empty_i => fifo_empty_i,
        fifo_prog_full_o => fifo_prog_full_o,
        uuid_uuid_o => uuid_uuid_o,
        uuid_uuid_i => uuid_uuid_i,

        -- Register Memory Port Interface
        Addr => Addr,
        Wr => Wr,
        ByteEna => ByteEna,
        WrData => WrData,
        Rd => Rd,
        RdData => RdData,
        RdValid => RdValid
    );

    --------------------------------------------------------------------------------
    -- Test Sequences
    --------------------------------------------------------------------------------

    test_runner_watchdog(runner, 1 ms);

    p_stim : process
    begin
        test_runner_setup(runner, runner_cfg);

        while test_suite loop
            -- reset
            resetn <= '0';
            wait until rising_edge(clk);
            resetn <= '1';
            wait until rising_edge(clk);
        end loop;
        test_runner_cleanup(runner);
    end process;
end;