library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- ==========================================================
-- ANTIRREBOTES
-- Filtra los rebotes de un pulsador.
-- Se utiliza después del sincronizador y antes del detector de flanco.
-- El genérico permite modificar el tiempo de filtrado, por defecto: 20 ms con un reloj de 100 MHz.
-- ==========================================================

entity antirrebotes is
    generic (
        CICLOS_ESTABLES : positive := 2000000
    );
    Port (
        CLK      : in  std_logic;
        SYNC_IN  : in  std_logic;
        DEB_OUT  : out std_logic
    );
end antirrebotes;

architecture Behavioral of antirrebotes is

    -- Almacena el último valor aceptado de la entrada.
    signal estado_estable : std_logic := '0';

    -- Cuenta los ciclos durante los que la entrada mantiene un valor diferente al estado aceptado.
    signal contador : natural range 0 to CICLOS_ESTABLES - 1 := 0;

begin

    process(CLK)
    begin
        if rising_edge(CLK) then

            if SYNC_IN = estado_estable then

                -- La entrada coincide con el estado aceptado.
                -- Se reinicia el contador.
                contador <= 0;

            elsif contador = CICLOS_ESTABLES - 1 then

                -- La entrada ha permanecido estable el tiempo necesario para aceptar el cambio.
                estado_estable <= SYNC_IN;
                contador <= 0;

            else

                -- Cuenta mientras la entrada mantiene el nuevo valor.
                contador <= contador + 1;

            end if;

        end if;
    end process;

    -- Salida filtrada que recibirá el detector de flanco.
    DEB_OUT <= estado_estable;

end Behavioral;