library ieee;
    use ieee.std_logic_1164.all;
    use ieee.numeric_std.all;

library vunit_lib;
    use vunit_lib.axi_lite_master_pkg.all;
    context vunit_lib.vunit_context;
    context vunit_lib.vc_context;

use work.all_supported_cases_regblock_pkg.all;


entity tb_all is
    generic (
        runner_cfg : string := runner_cfg_default
    );
end entity tb_all;

architecture sim of tb_all is

    constant axil_bus : bus_master_t := new_bus(data_length => 32, address_length => ADDR_WIDTH);

    signal clk           : std_logic := '0';
    signal resetn        : std_logic := '0';
    signal s_axi_ArAddr  : std_logic_vector(ADDR_WIDTH - 1 downto 0);
    signal s_axi_ArValid : std_logic;
    signal s_axi_ArReady : std_logic;
    signal s_axi_AwAddr  : std_logic_vector(ADDR_WIDTH - 1 downto 0);
    signal s_axi_AwValid : std_logic;
    signal s_axi_AwReady : std_logic;
    signal s_axi_WData   : std_logic_vector(31 downto 0);
    signal s_axi_WStrb   : std_logic_vector(3 downto 0);
    signal s_axi_WValid  : std_logic;
    signal s_axi_WReady  : std_logic;
    signal s_axi_BResp   : std_logic_vector(1 downto 0);
    signal s_axi_BValid  : std_logic;
    signal s_axi_BReady  : std_logic;
    signal s_axi_RData   : std_logic_vector(31 downto 0);
    signal s_axi_RResp   : std_logic_vector(1 downto 0);
    signal s_axi_RValid  : std_logic;
    signal s_axi_RReady  : std_logic;

    signal addr     : std_logic_vector(ADDR_WIDTH - 1 downto 0);
    signal wr_en    : std_logic;
    signal wr_strb  : std_logic_vector(3 downto 0);
    signal wr_data  : std_logic_vector(31 downto 0);
    signal rd_en    : std_logic;
    signal rd_data  : std_logic_vector(31 downto 0) := (others => '0');
    signal rd_valid : std_logic := '0';

    signal control_enable_o        : std_logic_vector(0 downto 0);
    signal control_mode_o          : std_logic_vector(1 downto 0);
    signal control_threshold_o     : std_logic_vector(7 downto 0);
    signal control_pad_o           : std_logic_vector(15 downto 0);

    signal status_busy_i           : std_logic_vector(0 downto 0) := (others => '0');
    signal status_error_i          : std_logic_vector(0 downto 0) := (others => '0');
    signal status_fill_level_i     : std_logic_vector(7 downto 0) := (others => '0');
    signal status_code_i           : std_logic_vector(15 downto 0) := (others => '0');

    signal shared_token_o          : std_logic_vector(7 downto 0);
    signal shared_token_i          : std_logic_vector(7 downto 0) := (others => '0');
    signal shared_token_we_i       : std_logic := '0';
    signal shared_count_o          : std_logic_vector(15 downto 0);
    signal shared_count_i          : std_logic_vector(15 downto 0) := (others => '0');
    signal shared_count_we_i       : std_logic := '0';
    signal shared_valid_o          : std_logic_vector(0 downto 0);
    signal shared_valid_i          : std_logic_vector(0 downto 0) := (others => '0');
    signal shared_valid_we_i       : std_logic := '0';
    signal shared_shared_pad_o     : std_logic_vector(6 downto 0);
    signal shared_shared_pad_i     : std_logic_vector(6 downto 0) := (others => '0');
    signal shared_shared_pad_we_i  : std_logic := '0';

    signal irq_status_irq0_o       : std_logic_vector(0 downto 0);
    signal irq_status_irq1_o       : std_logic_vector(0 downto 0);
    signal irq_status_sticky_o     : std_logic_vector(3 downto 0);

    signal irq_set_set0_o          : std_logic_vector(0 downto 0);
    signal irq_set_set1_o          : std_logic_vector(0 downto 0);
    signal irq_set_set_vec_o       : std_logic_vector(3 downto 0);

    signal ro_wire_device_id_o     : std_logic_vector(31 downto 0);

    signal mixed_ctrl_o            : std_logic_vector(0 downto 0);
    signal mixed_clr_flag_o        : std_logic_vector(0 downto 0);
    signal mixed_set_flag_o        : std_logic_vector(0 downto 0);
    signal mixed_hw_stat_i         : std_logic_vector(0 downto 0) := (others => '0');
    signal mixed_shared_payload_o  : std_logic_vector(23 downto 0);
    signal mixed_shared_payload_i  : std_logic_vector(23 downto 0) := (others => '0');
    signal mixed_shared_payload_we_i : std_logic := '0';

begin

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

    uut : entity work.all_supported_cases_regblock
    port map (
        clk                     => clk,
        rst                     => not resetn,
        control_enable_o        => control_enable_o,
        control_mode_o          => control_mode_o,
        control_threshold_o     => control_threshold_o,
        control_pad_o           => control_pad_o,
        status_busy_i           => status_busy_i,
        status_error_i          => status_error_i,
        status_fill_level_i     => status_fill_level_i,
        status_code_i           => status_code_i,
        shared_token_o          => shared_token_o,
        shared_token_i          => shared_token_i,
        shared_token_we_i       => shared_token_we_i,
        shared_count_o          => shared_count_o,
        shared_count_i          => shared_count_i,
        shared_count_we_i       => shared_count_we_i,
        shared_valid_o          => shared_valid_o,
        shared_valid_i          => shared_valid_i,
        shared_valid_we_i       => shared_valid_we_i,
        shared_shared_pad_o     => shared_shared_pad_o,
        shared_shared_pad_i     => shared_shared_pad_i,
        shared_shared_pad_we_i  => shared_shared_pad_we_i,
        irq_status_irq0_o       => irq_status_irq0_o,
        irq_status_irq1_o       => irq_status_irq1_o,
        irq_status_sticky_o     => irq_status_sticky_o,
        irq_set_set0_o          => irq_set_set0_o,
        irq_set_set1_o          => irq_set_set1_o,
        irq_set_set_vec_o       => irq_set_set_vec_o,
        ro_wire_device_id_o     => ro_wire_device_id_o,
        mixed_ctrl_o            => mixed_ctrl_o,
        mixed_clr_flag_o        => mixed_clr_flag_o,
        mixed_set_flag_o        => mixed_set_flag_o,
        mixed_hw_stat_i         => mixed_hw_stat_i,
        mixed_shared_payload_o  => mixed_shared_payload_o,
        mixed_shared_payload_i  => mixed_shared_payload_i,
        mixed_shared_payload_we_i => mixed_shared_payload_we_i,
        addr                    => addr,
        wr_en                   => wr_en,
        wr_strb                 => wr_strb,
        wr_data                 => wr_data,
        rd_en                   => rd_en,
        rd_data                 => rd_data,
        rd_valid                => rd_valid
    );

    test_runner_watchdog(runner, 2 ms);

    p_stim : process
        variable reg_val : std_logic_vector(31 downto 0);
    begin
        test_runner_setup(runner, runner_cfg);

        while test_suite loop
            reg_val := (others => '0');
            resetn <= '0';
            shared_token_we_i <= '0';
            shared_count_we_i <= '0';
            shared_valid_we_i <= '0';
            shared_shared_pad_we_i <= '0';
            mixed_shared_payload_we_i <= '0';
            status_busy_i <= "0";
            status_error_i <= "0";
            status_fill_level_i <= (others => '0');
            status_code_i <= (others => '0');
            mixed_hw_stat_i <= "0";
            wait until rising_edge(clk);
            resetn <= '1';
            wait until rising_edge(clk);

            if run("reset_values") then
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_SCRATCH_OFFSET, expected => x"A5A55A5A", msg => "scratch reset");
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_CONTROL_OFFSET, expected => x"00001205", msg => "control reset");
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_STATUS_OFFSET, expected => x"00000000", msg => "status reset");
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_SHARED_OFFSET, expected => x"00000100", msg => "shared reset");
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_IRQ_STATUS_OFFSET, expected => x"000000F3", msg => "irq_status reset");
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_IRQ_SET_OFFSET, expected => x"00000000", msg => "irq_set reset");
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_RO_WIRE_OFFSET, expected => x"C001CAFE", msg => "ro_wire reset");
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_MIXED_OFFSET, expected => x"00000002", msg => "mixed reset");
            end if;

            if run("scratch_rw_and_strobe") then
                write_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_SCRATCH_OFFSET, x"11223344");
                wait_until_idle(net, axil_bus);
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_SCRATCH_OFFSET, expected => x"11223344", msg => "scratch full write");

                write_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_SCRATCH_OFFSET, x"AAAABBBB", byte_enable => "0011");
                wait_until_idle(net, axil_bus);
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_SCRATCH_OFFSET, expected => x"1122BBBB", msg => "scratch byte strobe write");
            end if;

            if run("status_hw_write_sw_readonly") then
                status_busy_i <= "1";
                status_error_i <= "1";
                status_fill_level_i <= x"5A";
                status_code_i <= x"BEEF";
                wait until rising_edge(clk);
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_STATUS_OFFSET, expected => x"BEEF5A03", msg => "status reflects hardware");

                write_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_STATUS_OFFSET, x"00000000");
                wait_until_idle(net, axil_bus);
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_STATUS_OFFSET, expected => x"BEEF5A03", msg => "status remains read-only for SW");
            end if;

            if run("shared_sw_hw_override") then
                write_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_SHARED_OFFSET, x"AA55FF11");
                wait_until_idle(net, axil_bus);
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_SHARED_OFFSET, expected => x"AA55FF11", msg => "shared SW write");

                shared_token_i <= x"3C";
                shared_count_i <= x"1234";
                shared_valid_i <= "1";
                shared_shared_pad_i <= "1010101";
                shared_token_we_i <= '1';
                shared_count_we_i <= '1';
                shared_valid_we_i <= '1';
                shared_shared_pad_we_i <= '1';
                wait until rising_edge(clk);
                shared_token_we_i <= '0';
                shared_count_we_i <= '0';
                shared_valid_we_i <= '0';
                shared_shared_pad_we_i <= '0';
                wait until rising_edge(clk);

                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_SHARED_OFFSET, expected => x"AB12343C", msg => "shared HW override");
            end if;

            if run("irq_status_w1c") then
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_IRQ_STATUS_OFFSET, expected => x"000000F3", msg => "irq_status initial");

                write_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_IRQ_STATUS_OFFSET, x"00000001");
                wait_until_idle(net, axil_bus);
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_IRQ_STATUS_OFFSET, expected => x"000000F2", msg => "irq0 cleared by W1C");

                write_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_IRQ_STATUS_OFFSET, x"00000010");
                wait_until_idle(net, axil_bus);
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_IRQ_STATUS_OFFSET, expected => x"000000E2", msg => "sticky bit 4 cleared by W1C");
            end if;

            if run("irq_set_w1s") then
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_IRQ_SET_OFFSET, expected => x"00000000", msg => "irq_set initial");

                write_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_IRQ_SET_OFFSET, x"00000031");
                wait_until_idle(net, axil_bus);
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_IRQ_SET_OFFSET, expected => x"00000031", msg => "W1S set");

                write_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_IRQ_SET_OFFSET, x"00000000");
                wait_until_idle(net, axil_bus);
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_IRQ_SET_OFFSET, expected => x"00000031", msg => "W1S not cleared by zero write");
            end if;

            if run("ro_wire_sw_readonly") then
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_RO_WIRE_OFFSET, expected => x"C001CAFE", msg => "ro_wire reset");
                write_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_RO_WIRE_OFFSET, x"DEADBEEF");
                wait_until_idle(net, axil_bus);
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_RO_WIRE_OFFSET, expected => x"C001CAFE", msg => "ro_wire should ignore SW writes");
            end if;

            if run("mixed_register_behavior") then
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_MIXED_OFFSET, expected => x"00000002", msg => "mixed reset");

                write_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_MIXED_OFFSET, x"11223305");
                wait_until_idle(net, axil_bus);
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_MIXED_OFFSET, expected => x"11223307", msg => "mixed SW write");

                mixed_hw_stat_i <= "1";
                mixed_shared_payload_i <= x"00FACE";
                mixed_shared_payload_we_i <= '1';
                wait until rising_edge(clk);
                mixed_shared_payload_we_i <= '0';
                wait until rising_edge(clk);

                reg_val := x"00FACE0F";
                check_axi_lite(net, axil_bus, ALL_SUPPORTED_CASES_MIXED_OFFSET, expected => reg_val, msg => "mixed HW update and set/clear bits");
            end if;

        end loop;

        test_runner_cleanup(runner);
    end process;
end;
