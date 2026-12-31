library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- ==========================================================
-- TEMPORIZADOR PARAMETRIZABLE
-- Cuenta un número de ciclos desde que recibe una orden de inicio.
-- Genera un pulso FIN de un ciclo cuando termina.
-- El tiempo se configura mediante un generico.
-- ==========================================================

entity temporizador is
    generic (
        CICLOS_MAX : positive := 100000000
    );
    port (
        CLK    : in  std_logic;
        RESET  : in  std_logic;
        INICIO : in  std_logic;
        FIN    : out std_logic
    );
end temporizador;

architecture Behavioral of temporizador is

    -- Estados internos del temporizador
    type estado_t is (ESPERA, CONTANDO, ESPERA_LIBERACION);
    signal estado : estado_t := ESPERA;

    -- Contador de ciclos
    signal contador : natural range 0 to CICLOS_MAX - 1 := 0;

    -- Salida de fin de temporizacion
    signal fin_reg : std_logic := '0';

begin

    process(CLK)
    begin
        if rising_edge(CLK) then

            -- FIN permanece activo un único ciclo
            fin_reg <= '0';

            -- RESET activo a nivel bajo
            if RESET = '0' then
                contador <= 0;
                estado <= ESPERA;

            else
                case estado is

                    when ESPERA =>
                        contador <= 0;

                        -- Comienza una nueva temporización
                        if INICIO = '1' then
                            estado <= CONTANDO;
                        end if;

                    when CONTANDO =>

                        -- Comprueba si ha terminado la cuenta
                        if contador = CICLOS_MAX - 1 then
                            fin_reg <= '1';
                            contador <= 0;
                            estado <= ESPERA_LIBERACION;
                        else
                            contador <= contador + 1;
                        end if;

                    when ESPERA_LIBERACION =>

                        -- Evita repetir la temporización mientras INICIO siga activo
                        if INICIO = '0' then
                            estado <= ESPERA;
                        end if;
                end case;
            end if;
        end if;
    end process;
    FIN <= fin_reg;

end Behavioral;
