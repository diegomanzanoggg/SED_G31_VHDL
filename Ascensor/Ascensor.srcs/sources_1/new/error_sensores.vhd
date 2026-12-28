library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


-- Devuelve ERROR_SENSOR a '1' si hay mas de dos sensores activos, en cuanto vuelve a haber 
-- solo uno activo se quita la señal de error y tmb puedes quitar la señal de error con reseet
-- aunque haya dos sensores activos, eso hay que hacer algo

entity error_sensores is
    port (
        CLK          : in  std_logic;
        RESET          : in  std_logic;                      
        SENSOR_IN    : in  std_logic_vector(3 downto 0); 
        ERROR_SENSOR : out std_logic                      
    );
end error_sensores;

architecture Behavioral of error_sensores is

begin

    process(CLK)
        variable count : integer range 0 to 4;
    begin
        if rising_edge(CLK) then
            if RESET = '1' then
                ERROR_SENSOR <= '0';
            else
                -- Cuenta cuántos sensores están a '1' en este ciclo
                count := 0;
                for i in SENSOR_IN'range loop
                    if SENSOR_IN(i) = '1' then
                        count := count + 1;
                    end if;
                end loop;

                if count >= 2 then
                    ERROR_SENSOR <= '1';
                else
                    ERROR_SENSOR <= '0';
                end if;
            end if;
        end if;
    end process;
    
end Behavioral;