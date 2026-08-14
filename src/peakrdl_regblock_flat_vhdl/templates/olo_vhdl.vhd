--------------------------------------------------------------------------------
-- Register Map Package
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package {{ map_name }}_reg_pkg is
{% for reg in registers %}
    constant REG_{{ reg.name|upper }}_OFFSET_INT : natural := {{ reg.offset }};
    constant REG_{{ reg.name|upper }}_OFFSET     : std_logic_vector({{ addr_width - 1 }} downto 0) := {{ reg.offset_hex }};
{% endfor %}
end package {{ map_name }}_reg_pkg;

--------------------------------------------------------------------------------
-- Register Block Entity
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.{{ map_name }}_reg_pkg.all;

entity {{ map_name }}_reg_block is
    generic (
        AxiAddrWidth_g : integer := {{ addr_width }};
        AxiDataWidth_g : integer := 32
    );
    port (
        Clk         : in  std_logic;
        Rst         : in  std_logic;

        -- Open-Logic AXI-Lite Register Memory Port Interface
        Rb_Addr     : in  std_logic_vector(AxiAddrWidth_g - 1 downto 0);
        Rb_Wr       : in  std_logic;
        Rb_ByteEna  : in  std_logic_vector((AxiDataWidth_g/8) - 1 downto 0);
        Rb_WrData   : in  std_logic_vector(AxiDataWidth_g - 1 downto 0);
        Rb_Rd       : in  std_logic;
        Rb_RdData   : out std_logic_vector(AxiDataWidth_g - 1 downto 0);
        Rb_RdValid  : out std_logic;

        -- Functional Register Outputs to IP Core
{%- for reg in registers %}
  {%- for field in reg.fields %}
        {{ reg.name }}_{{ field.name }}_o : out std_logic_vector({{ field.width - 1 }} downto 0);
  {%- endfor %}
{%- endfor %}
    );
end entity {{ map_name }}_reg_block;

architecture rtl of {{ map_name }}_reg_block is

    -- Internal Register Storage Signals (32-bit aligned per register)
{%- for reg in registers %}
    signal reg_{{ reg.name }}_q : std_logic_vector(31 downto 0);
{%- endfor %}

begin

    -- Write Decoding Process
    process(Clk, Rst)
    begin
        if Rst = '1' then
{%- for reg in registers %}
  {%- set total_w = namespace(val=0) %}
  {%- for field in reg.fields %}
            reg_{{ reg.name }}_q({{ field.msb }} downto {{ field.lsb }}) <= std_logic_vector(to_unsigned({{ field.reset_val }}, {{ field.width }}));
  {%- endfor %}
{%- endfor %}
        elsif rising_edge(Clk) then
            if Rb_Wr = '1' then
                case Rb_Addr is
{% for reg in registers %}
                    when REG_{{ reg.name|upper }}_OFFSET =>
                        -- Apply Byte Enables
                        for i in 0 to (AxiDataWidth_g/8 - 1) loop
                            if Rb_ByteEna(i) = '1' then
                                reg_{{ reg.name }}_q(i*8 + 7 downto i*8) <= Rb_WrData(i*8 + 7 downto i*8);
                            end if;
                        end loop;
{% endfor %}
                    when others =>
                        null;
                end case;
            end if;
        end if;
    end process;

    -- Read Decoding & Response Process (combinational address decode, registered valid/data)
    process(Clk, Rst)
    begin
        if Rst = '1' then
            Rb_RdData  <= (others => '0');
            Rb_RdValid <= '0';
        elsif rising_edge(Clk) then
            Rb_RdValid <= '0'; -- default single-cycle pulse
            Rb_RdData  <= (others => '0');

            if Rb_Rd = '1' then
                Rb_RdValid <= '1';
                case Rb_Addr is
{% for reg in registers %}
                    when REG_{{ reg.name|upper }}_OFFSET =>
                        Rb_RdData({{ (reg.size * 8) - 1 }} downto 0) <= reg_{{ reg.name }}_q({{ (reg.size * 8) - 1 }} downto 0);
{% endfor %}
                    when others =>
                        Rb_RdData <= (others => '0');
                end case;
            end if;
        end if;
    end process;

    -- Map Internal Registers to Out Ports
{%- for reg in registers %}
  {%- for field in reg.fields %}
    {{ reg.name }}_{{ field.name }}_o <= reg_{{ reg.name }}_q({{ field.msb }} downto {{ field.lsb }});
  {%- endfor %}
{%- endfor %}

end architecture rtl;