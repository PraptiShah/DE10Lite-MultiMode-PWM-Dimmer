library ieee;
use ieee.std_logic_1164.all;

entity mode_ctrl is
  port (
    mode_sel   : in  std_logic_vector(1 downto 0); -- 00 MAN, 01 FADE, 10 RAND
    duty_man   : in  std_logic_vector(6 downto 0);
    duty_fade  : in  std_logic_vector(6 downto 0);
    duty_rand  : in  std_logic_vector(6 downto 0);
    duty_out   : out std_logic_vector(6 downto 0)
  );
end entity;

architecture rtl of mode_ctrl is
begin
  process(mode_sel, duty_man, duty_fade, duty_rand)
  begin
    case mode_sel is
      when "00" => duty_out <= duty_man;
      when "01" => duty_out <= duty_fade;
      when "10" => duty_out <= duty_rand;
      when others => duty_out <= duty_man;
    end case;
  end process;
end architecture;
