library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity codificador is
    port(
        PISO_IN    : in  std_logic_vector(3 downto 0);
        SENSOR_IN  : in  std_logic_vector(3 downto 0);
        PISO_OUT   : out std_logic_vector(1 downto 0);
        SENSOR_OUT : out std_logic_vector(1 downto 0);
        HAY_LLAMADA: out std_logic;
        HAY_SENSOR : out std_logic
    );
end codificador;

architecture Dataflow of codificador is
begin

    with PISO_IN select
        PISO_OUT <= "00" when "0001",
                    "01" when "0010",
                    "10" when "0100",
                    "11" when "1000",
                    "00" when others;

    with SENSOR_IN select
        SENSOR_OUT <= "00" when "0001",
                      "01" when "0010",
                      "10" when "0100",
                      "11" when "1000",
                      "00" when others;
                      
    HAY_LLAMADA <= '0' when PISO_IN = "0000" else '1';
    HAY_SENSOR  <= '0' when (SENSOR_IN = "0000") else '1';

end Dataflow;