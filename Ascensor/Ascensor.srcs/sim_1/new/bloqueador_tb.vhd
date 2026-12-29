library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity bloqueador_tb is
end bloqueador_tb;

architecture Behavioral of bloqueador_tb is

    constant CLK_PERIOD : time := 10 ns;

    signal CLK           : std_logic := '0';
    signal RESET         : std_logic := '1'; 
    signal CLEAR         : std_logic := '0';
    signal PISO_IN       : std_logic_vector(3 downto 0) := (others => '0');
    signal PISO_OUT      : std_logic_vector(3 downto 0);
    signal BLOQUEADO_OUT : std_logic;

begin

    uut: entity work.bloqueador
        port map (
            CLK           => CLK,
            RESET         => RESET,
            CLEAR         => CLEAR,
            PISO_IN       => PISO_IN,
            PISO_OUT      => PISO_OUT,
            BLOQUEADO_OUT => BLOQUEADO_OUT
        );

    -- Reloj de 100 MHz (periodo 10 ns)
    clk_process: process
    begin
        CLK <= '0';
        wait for CLK_PERIOD / 2;
        CLK <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    stim_proc: process
    begin
        -- Reset inicial (activo en '0')
        RESET <= '0';
        wait for 2 * CLK_PERIOD;
        RESET <= '1';
        wait until rising_edge(CLK);
        -- assert BLOQUEADO_OUT = '0' and PISO_OUT = "0000" report "Error tras reset" severity failure;

        -- Pulso de 1 ciclo en planta 2 (como tras sincronizador + detector de flanco)
        wait until falling_edge(CLK);
        PISO_IN <= "0100";
        wait until falling_edge(CLK);
        PISO_IN <= "0000";

        wait for 3 * CLK_PERIOD;

        -- Pulsos de 1 ciclo en otras plantas mientras esta bloqueado (debe ignorar)
        wait until falling_edge(CLK);
        PISO_IN <= "0010";
        wait until falling_edge(CLK);
        PISO_IN <= "0000";

        wait for 2 * CLK_PERIOD;

        wait until falling_edge(CLK);
        PISO_IN <= "1000";
        wait until falling_edge(CLK);
        PISO_IN <= "0000";

        wait for 2 * CLK_PERIOD;

        -- Pulso CLEAR de 1 ciclo desde la FSM al llegar
        wait until falling_edge(CLK);
        CLEAR <= '1';
        wait until falling_edge(CLK);
        CLEAR <= '0';

        wait for 2 * CLK_PERIOD;

        -- Pulsacion simultanea (prioridad en bit 0)
        wait until falling_edge(CLK);
        PISO_IN <= "1001";
        wait until falling_edge(CLK);
        PISO_IN <= "0000";

        wait for 3 * CLK_PERIOD;

        -- CLEAR y pulsacion a la vez
        wait until falling_edge(CLK);
        CLEAR   <= '1';
        PISO_IN <= "0010";
        wait until falling_edge(CLK);
        CLEAR   <= '0';
        PISO_IN <= "0000";

        wait for 3 * CLK_PERIOD;

        -- Reset durante CLEAR
        wait until falling_edge(CLK);
        CLEAR <= '1';
        RESET <= '0';
        wait for 2 * CLK_PERIOD;
        CLEAR <= '0';
        RESET <= '1';
        -- assert BLOQUEADO_OUT = '0' report "Error en reset" severity warning;

        wait for 4 * CLK_PERIOD;
        wait;
    end process;

end Behavioral;