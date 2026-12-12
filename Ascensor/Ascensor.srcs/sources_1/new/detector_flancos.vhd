
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

--Detector de flanco ascendente
--Genera pulso de ciclo CLK cuando señal cambia de 0 a 1

entity detector_flanco is
    Port ( 
        CLK       : in  std_logic;
        SYNC_IN   : in  std_logic;
        EDGE      : out std_logic
    );
end detector_flanco;

architecture Behavioral of detector_flanco is
    signal entrada_anterior : std_logic := '0'; --Valor entrada del ciclo anterior
begin
process(CLK)
    begin
        if rising_edge(CLK) then
            EDGE <= SYNC_IN and not entrada_anterior; -- Detecta transición 0 -> 1
            entrada_anterior <= SYNC_IN; -- Guarda el valor actual para el siguiente ciclo

        end if;
    end process;

end Behavioral;
