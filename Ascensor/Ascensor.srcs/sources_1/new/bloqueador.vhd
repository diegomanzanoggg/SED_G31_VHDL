library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Se encarga de que al codificador le llegue PISO_OUT, un vector de 4 bits que solo tiene un
-- bit a '1'. En cuanto uno de los cuatro bits se activa bloquea y deja de hacer caso a las
-- pulsaciones que deberian activar otro bit. La FSM se encarga de desbloquear enviando CLEAR
-- cuando el ascensor llega a la planta que se le ha indicado.


entity bloqueador is
    port(
        CLK           : in  std_logic;
        RESET         : in  std_logic; 
        CLEAR         : in  std_logic; 
        PISO_IN       : in  std_logic_vector(3 downto 0);
        PISO_OUT      : out std_logic_vector(3 downto 0);
        BLOQUEADO_OUT : out std_logic
    );
end bloqueador;

architecture Behavioral of bloqueador is
    signal piso : std_logic_vector(3 downto 0) := (others => '0');
    signal bloqueo : std_logic := '0';
begin

    process(CLK)
    begin
        if rising_edge(CLK) then
            if RESET = '0' then
                piso <= (others => '0');
                bloqueo <= '0';
            elsif CLEAR = '1' then
                piso <= (others => '0');
                bloqueo <= '0';
            elsif bloqueo = '0' then
                if PISO_IN(0) = '1' then
                    piso <= "0001";
                    bloqueo <= '1';
                elsif PISO_IN(1) = '1' then
                    piso <= "0010";
                    bloqueo <= '1';
                elsif PISO_IN(2) = '1' then
                    piso <= "0100";
                    bloqueo <= '1';
                elsif PISO_IN(3) = '1' then
                    piso <= "1000";
                    bloqueo <= '1';
                end if;
            end if;
        end if;
    end process;

    PISO_OUT      <= piso;
    BLOQUEADO_OUT <= bloqueo;

end Behavioral;