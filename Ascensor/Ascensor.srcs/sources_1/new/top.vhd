library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.numeric_std.ALL;

entity top is
port(
    piso: in std_logic_vector (3 downto 0);
    sensor_piso: in std_logic_vector (3 downto 0);
    clk : in std_logic;
    reset : in std_logic;
    puerta : out std_logic;
    motor : out std_logic_vector (1 downto 0)
    );
end top;

architecture Behavioral of top is

begin


end Behavioral;
