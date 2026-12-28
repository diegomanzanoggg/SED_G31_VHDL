library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Se encarga de que al codificador le llegue PISO_OUT, un vector de 4 bits que solo tiene un
-- bit a '1'. En cuanto uno de los cuatro bits se activa bloquea y deja de hacer caso a las 
-- pulsaciones que deberian activar otro bit. La FSM o algo se encarga de desbloquear cuando 
-- el ascensor llega a la planta que se le ha indicado.

entity bloqueador is
    port(
        CLK : in std_logic;
        RESET : in std_logic;
        PISO_IN : in std_logic_vector(3 downto 0);
        PISO_OUT : out std_logic_vector(3 downto 0);
        BLOQUEADO_IN : in std_logic;
        BLOQUEADO_OUT : out std_logic
    );
end bloqueador;

architecture Behavioral of bloqueador is

begin

process(clk)
    variable elegido : std_logic_vector ( 3 downto 0);
    begin
        if rising_edge(CLK) then
            elegido := (others => '0');
            
            if RESET = '1' then
                BLOQUEADO_OUT <= '0';
                PISO_OUT      <= (others => '0');
            else
                if BLOQUEADO_IN = '1' then
                    BLOQUEADO_OUT <= '1';
                elsif PISO_IN(0) = '1' then
                    elegido(0) := '1';
                elsif PISO_IN(1) = '1' then
                    elegido(1) := '1';
                elsif PISO_IN(2) = '1' then
                    elegido(2) := '1';
                elsif PISO_IN(3) = '1' then
                    elegido(3) := '1';
                end if;
            
                if elegido /= "0000" then
                    BLOQUEADO_OUT <= '1';
                elsif BLOQUEADO_IN = '0' then
                    BLOQUEADO_OUT <= '0';
                end if;

                PISO_OUT <= elegido;          
            end if;
        end if;
    end process;

end Behavioral;
