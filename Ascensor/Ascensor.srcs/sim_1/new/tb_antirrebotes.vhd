library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- ==========================================================
-- TESTBENCH DEL ANTIRREBOTES
--
-- Comprueba el funcionamiento del filtro de rebotes.
--
-- Para acelerar la simulacion se utiliza un tiempo
-- de filtrado de 5 ciclos de reloj.
--
-- No necesita conexiones fisicas con la FPGA.
-- ==========================================================

entity tb_antirrebotes is
end tb_antirrebotes;

architecture Behavioral of tb_antirrebotes is

    -- Periodo del reloj: 10 ns (100 MHz).
    constant PERIODO_CLK : time := 10 ns;

    -- Numero de ciclos necesarios para aceptar un cambio.
    constant CICLOS_PRUEBA : positive := 5;

    -- Senales de prueba.
    signal CLK     : std_logic := '0';
    signal SYNC_IN : std_logic := '0';
    signal DEB_OUT : std_logic;

begin

    -- Generacion del reloj de 100 MHz.
    CLK <= not CLK after PERIODO_CLK / 2;

    -- Instancia del antirrebotes que vamos a comprobar.
    DUT : entity work.antirrebotes
        generic map (
            CICLOS_ESTABLES => CICLOS_PRUEBA
        )
        port map (
            CLK     => CLK,
            SYNC_IN => SYNC_IN,
            DEB_OUT => DEB_OUT
        );

    -- Proceso que simula las pulsaciones del usuario.
    estimulos : process
    begin

        -- Estado inicial: pulsador sin accionar.
        SYNC_IN <= '0';
        wait for 30 ns;

        assert DEB_OUT = '0'
            report "ERROR: salida inicial incorrecta"
            severity error;

        -- PRUEBA 1: rebotes cortos al pulsar.
        SYNC_IN <= '1';
        wait for 20 ns;

        SYNC_IN <= '0';
        wait for 20 ns;

        SYNC_IN <= '1';
        wait for 20 ns;

        SYNC_IN <= '0';
        wait for 20 ns;

        assert DEB_OUT = '0'
            report "ERROR: se han aceptado rebotes cortos"
            severity error;

        -- PRUEBA 2: pulsacion estable.
        SYNC_IN <= '1';
        wait for 70 ns;

        assert DEB_OUT = '1'
            report "ERROR: no se ha reconocido la pulsacion"
            severity error;

        -- PRUEBA 3: mantener pulsado el boton.
        wait for 100 ns;

        assert DEB_OUT = '1'
            report "ERROR: la salida no permanece activa"
            severity error;

        -- PRUEBA 4: rebotes al soltar el boton.
        SYNC_IN <= '0';
        wait for 20 ns;

        SYNC_IN <= '1';
        wait for 20 ns;

        SYNC_IN <= '0';
        wait for 20 ns;

        SYNC_IN <= '1';
        wait for 20 ns;

        assert DEB_OUT = '1'
            report "ERROR: se han aceptado rebotes al soltar"
            severity error;

        -- PRUEBA 5: liberacion estable.
        SYNC_IN <= '0';
        wait for 70 ns;

        assert DEB_OUT = '0'
            report "ERROR: no se ha reconocido la liberacion"
            severity error;

        -- Fin de las comprobaciones.
        report "TESTBENCH ANTIRREBOTES: TODAS LAS PRUEBAS SUPERADAS"
            severity note;

        wait;

    end process;

end Behavioral;