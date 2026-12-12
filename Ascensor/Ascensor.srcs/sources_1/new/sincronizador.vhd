
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

--Sincro de 2 estapas
--Sincroniza una selas asíncrona con el reloj del sistema

entity sincronizador is
    Port ( 
      CLK : in std_logic;
      ASYNC_IN : in std_logic;
      SYNC_OUT : out std_logic
    );
end sincronizador;

architecture Behavioral of sincronizador is
    signal sreg : std_logic_vector(1 downto 0);
begin
 process (CLK)
 begin
    if rising_edge(CLK) then
        sync_out <= sreg(1);
        sreg <= sreg(0) & async_in;
    end if;
 end process;
end Behavioral;
