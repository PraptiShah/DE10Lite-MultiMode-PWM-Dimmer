library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top_de10lite is
  port (
    CLK50   : in  std_logic;
    RESET_N : in  std_logic;

    SW      : in  std_logic_vector(5 downto 0);

    LEDR    : out std_logic_vector(1 downto 0);

    HEX0    : out std_logic_vector(7 downto 0);
    HEX1    : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of top_de10lite is

  component clkdiv_tick
    generic ( DIV : integer := 5000 );
    port ( clk : in std_logic; rst_n : in std_logic; tick : out std_logic );
  end component;

  component pwm_core
    generic ( CTR_WIDTH : integer := 16 );
    port (
      clk      : in  std_logic;
      rst_n    : in  std_logic;
      duty_pct : in  std_logic_vector(6 downto 0);
      tick_pwm : in  std_logic;
      pwm_out  : out std_logic
    );
  end component;

  component fade_gen
    port ( clk : in std_logic; rst_n : in std_logic; tick : in std_logic;
           duty_fade : out std_logic_vector(6 downto 0) );
  end component;

  component lfsr_random
    port ( clk : in std_logic; rst_n : in std_logic; tick : in std_logic;
           duty_rand : out std_logic_vector(6 downto 0) );
  end component;

  signal rst_n     : std_logic;
  signal tick_pwm  : std_logic;
  signal tick_slow : std_logic;

  signal mode_sel  : std_logic_vector(1 downto 0);
  signal sw_val    : unsigned(3 downto 0);

  signal duty_man_u : unsigned(6 downto 0);
  signal duty_sel_u : unsigned(6 downto 0);

  signal duty_man_sl  : std_logic_vector(6 downto 0);
  signal duty_fade_sl : std_logic_vector(6 downto 0);
  signal duty_rand_sl : std_logic_vector(6 downto 0);
  signal duty_sel_sl  : std_logic_vector(6 downto 0);

  signal pwm_out : std_logic;

begin
  rst_n    <= RESET_N;

  mode_sel <= SW(5 downto 4);
  sw_val   <= unsigned(SW(3 downto 0));

  manual_proc : process(sw_val)
    variable digit : integer range 0 to 9;
    variable d_int : integer range 0 to 99;
  begin
    if sw_val > 9 then digit := 9;
    else digit := to_integer(sw_val);
    end if;

    d_int := digit * 10;
    duty_man_u <= to_unsigned(d_int, 7);
  end process;

  duty_man_sl <= std_logic_vector(duty_man_u);

  u_pwm_tick : clkdiv_tick
    generic map ( DIV => 5000 )
    port map ( clk => CLK50, rst_n => rst_n, tick => tick_pwm );

  u_slow_tick : clkdiv_tick
    generic map ( DIV => 5_000_000 )
    port map ( clk => CLK50, rst_n => rst_n, tick => tick_slow );

  u_fade : fade_gen
    port map ( clk => CLK50, rst_n => rst_n, tick => tick_slow, duty_fade => duty_fade_sl );

  u_rand : lfsr_random
    port map ( clk => CLK50, rst_n => rst_n, tick => tick_slow, duty_rand => duty_rand_sl );

  u_mode : entity work.mode_ctrl
    port map (
      mode_sel  => mode_sel,
      duty_man  => duty_man_sl,
      duty_fade => duty_fade_sl,
      duty_rand => duty_rand_sl,
      duty_out  => duty_sel_sl
    );

  duty_sel_u <= unsigned(duty_sel_sl);

  u_pwm : pwm_core
    generic map ( CTR_WIDTH => 16 )
    port map (
      clk      => CLK50,
      rst_n    => rst_n,
      duty_pct => duty_sel_sl,
      tick_pwm => tick_pwm,
      pwm_out  => pwm_out
    );

  LEDR(0) <= pwm_out;

  alarm_proc : process(duty_sel_u)
  begin
    if duty_sel_u >= to_unsigned(80, 7) then
      LEDR(1) <= '1';
    else
      LEDR(1) <= '0';
    end if;
  end process;

  u_7seg : entity work.sevenseg
    port map (
      value_0_99 => std_logic_vector(duty_sel_u),
      HEX0       => HEX0,
      HEX1       => HEX1
    );

end architecture;
