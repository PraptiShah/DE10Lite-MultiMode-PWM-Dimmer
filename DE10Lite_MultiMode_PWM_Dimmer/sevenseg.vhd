library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity sevenseg is
  port (
    value_0_99 : in  std_logic_vector(6 downto 0);  
    HEX0       : out std_logic_vector(7 downto 0);  
    HEX1       : out std_logic_vector(7 downto 0)   
  );
end entity;

architecture rtl of sevenseg is

  function encode_digit(d : integer) return std_logic_vector is
    variable s : std_logic_vector(7 downto 0);
  begin
    case d is
      when 0 => s := "11000000";
      when 1 => s := "11111001";
      when 2 => s := "10100100";
      when 3 => s := "10110000";
      when 4 => s := "10011001";
      when 5 => s := "10010010";
      when 6 => s := "10000010";
      when 7 => s := "11111000";
      when 8 => s := "10000000";
      when 9 => s := "10010000";
      when others => s := "10111111"; 
    end case;
    return s;
  end function;

  signal v_int : integer range 0 to 99;
  signal ones  : integer range 0 to 9;
  signal tens  : integer range 0 to 9;

begin
  v_int <= to_integer(unsigned(value_0_99));
  tens  <= v_int / 10;
  ones  <= v_int mod 10;

  HEX0 <= encode_digit(ones);
  HEX1 <= encode_digit(tens);
end architecture;
