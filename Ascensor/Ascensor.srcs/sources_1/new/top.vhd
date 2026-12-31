library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.numeric_std.ALL;

-- Importante ser consistente con el formato antes de entregar, mayusculas
-- minusculas y tabulaciones

-- Habría que poner algo para ignorar las llamadas al piso en el que ya esta. Se puede hacer
-- aqui o en el bloqueador, algo tipo if piso(i) = sensor_piso(i) entonces ignoramos ese piso

entity top is
    port (
        piso        : in  std_logic_vector(3 downto 0);
        sensor_piso : in  std_logic_vector(3 downto 0);
        clk         : in  std_logic;
        reset       : in  std_logic;
        puerta      : out std_logic_vector(1 downto 0);
        motor       : out std_logic_vector(1 downto 0)
    );
end top;

architecture Behavioral of top is

    -- Declaracion de componentes
    component sincronizador
        port (
            CLK      : in  std_logic;
            ASYNC_IN : in  std_logic;
            SYNC_OUT : out std_logic
        );
    end component;

    component detector_flanco
        port (
            CLK     : in  std_logic;
            SYNC_IN : in  std_logic;
            EDGE    : out std_logic
        );
    end component;

    component bloqueador
        port (
            CLK           : in  std_logic;
            RESET         : in  std_logic;
            CLEAR         : in  std_logic;
            PISO_IN       : in  std_logic_vector(3 downto 0);
            PISO_OUT      : out std_logic_vector(3 downto 0);
            BLOQUEADO_OUT : out std_logic
        );
    end component;

    component error_sensores
        port (
            CLK          : in  std_logic;
            RESET        : in  std_logic;
            SENSOR_IN    : in  std_logic_vector(3 downto 0);
            ERROR_SENSOR : out std_logic
        );
    end component;

    component codificador
        port (
            PISO_IN     : in  std_logic_vector(3 downto 0);
            SENSOR_IN   : in  std_logic_vector(3 downto 0);
            PISO_OUT    : out std_logic_vector(1 downto 0);
            SENSOR_OUT  : out std_logic_vector(1 downto 0);
            HAY_LLAMADA : out std_logic;
            HAY_SENSOR  : out std_logic
        );
    end component;

    component fsm
        port (
            RESET  : in  std_logic;
            CLK    : in  std_logic;
            --PUSHBUTTON : in std_logic;
            MOTOR  : out std_logic_vector(1 downto 0);
            PUERTA : out std_logic_vector(1 downto 0)
        );
    end component;
    
    component antirrebotes
    generic (
        CICLOS_ESTABLES : positive := 2000000
    );
    port (
        CLK     : in  std_logic;
        SYNC_IN : in  std_logic;
        DEB_OUT : out std_logic
    );
end component;

    -- Signals
    signal piso_sync      : std_logic_vector(3 downto 0);
    signal piso_deb       : std_logic_vector(3 downto 0); -- para el antirrebotes
    signal piso_edge      : std_logic_vector(3 downto 0);
    signal piso_filtrado  : std_logic_vector(3 downto 0);
    signal sensor_sync    : std_logic_vector(3 downto 0);
    signal bloqueo_activo : std_logic;
    signal clear_bloqueo  : std_logic := '0'; 
    signal sensor_error   : std_logic;
    signal piso_cod       : std_logic_vector(1 downto 0);
    signal sensor_cod     : std_logic_vector(1 downto 0);
    signal hay_llamada    : std_logic;
    signal hay_sensor     : std_logic;

begin

    -- Port map de los modulos
    entrada_botones : for i in 0 to 3 generate
        sincronizadorr : sincronizador
            port map (
                CLK      => clk,
                ASYNC_IN => piso(i),
                SYNC_OUT => piso_sync(i)
            );

        -- Filtra los rebotes del pulsador antes de detectar el flanco
    filtrar_rebotes : antirrebotes
        generic map (
            CICLOS_ESTABLES => 2000000
        )
        port map (
            CLK     => clk,
            SYNC_IN => piso_sync(i),
            DEB_OUT => piso_deb(i)
        );

        guardar_flanco : detector_flanco
            port map (
                CLK     => clk,
                SYNC_IN => piso_deb(i), 
                EDGE    => piso_edge(i)
            );
    end generate;

    bloquear_pulsaciones : bloqueador
        port map (
            CLK           => clk,
            RESET         => reset,
            CLEAR         => clear_bloqueo,
            PISO_IN       => piso_edge,
            PISO_OUT      => piso_filtrado,
            BLOQUEADO_OUT => bloqueo_activo
        );

    entrada_switches : for i in 0 to 3 generate
        sincronizadorr : sincronizador
            port map (
                CLK      => clk,
                ASYNC_IN => sensor_piso(i),
                SYNC_OUT => sensor_sync(i)
            );
    end generate;

    eerror_sensores : error_sensores
        port map (
            CLK          => clk,
            RESET        => reset,
            SENSOR_IN    => sensor_sync,
            ERROR_SENSOR => sensor_error
        );

    codificadorr : codificador
        port map (
            PISO_IN     => piso_filtrado,
            SENSOR_IN   => sensor_sync,
            PISO_OUT    => piso_cod,
            SENSOR_OUT  => sensor_cod,
            HAY_LLAMADA => hay_llamada,
            HAY_SENSOR  => hay_sensor
        );

    maquina_estados : fsm
        port map (
            RESET  => reset,
            CLK    => clk,
            --PUSHBUTTON => cable2,
            MOTOR  => motor,
            PUERTA => puerta
        );

end Behavioral;