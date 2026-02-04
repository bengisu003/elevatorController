library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity termProjectTb is
end termProjectTb;

architecture Behavioral of termProjectTb is

    -- DUT sinyalleri
    signal clock : std_logic := '0';
    signal reset : std_logic := '1';

    signal katCagrilari   : std_logic_vector(3 downto 0) := (others => '0');
    signal kabinCagrilari : std_logic_vector(3 downto 0) := (others => '0');

    signal asiriYuk        : std_logic := '0';
    signal acilDurumButonu : std_logic := '0';

    signal motorUp    : std_logic;
    signal motorDown  : std_logic;

    signal doorOpen   : std_logic;
    signal doorClose  : std_logic;

    signal currentFloor : std_logic_vector(1 downto 0);
    signal emergencyLed : std_logic;

    constant clockPeriod : time := 10 ns;

begin

    ---------------- DUT ----------------
    uut: entity work.termProject
        port map (
            clock => clock,
            reset => reset,
            
            katCagrilari => katCagrilari,
            kabinCagrilari => kabinCagrilari,
            
            asiriYuk => asiriYuk,
            acilDurumButonu => acilDurumButonu,
            
            motorUp => motorUp,
            motorDown => motorDown,
            
            doorOpen => doorOpen,
            doorClose => doorClose,
            
            currentFloor => currentFloor,
            emergencyLed => emergencyLed
        );

    ---------------- CLOCK ----------------
    clock_process : process
    begin
        while true loop
            clock <= '0';
            wait for clockPeriod / 2;
            clock <= '1';
            wait for clockPeriod / 2;
        end loop;
    end process;

    ---------------- TEST SENARYOLARI ----------------
    stim_proc : process
    begin

        ----------------------------------------------------------------
        -- RESET
        ----------------------------------------------------------------
        wait for 30 ns;
        reset <= '0';
        wait for 100 ns;

        ----------------------------------------------------------------
        -- SENARYO 1 : FCFS + YUKARI HAREKET
        -- Önce 3. kat, sonra 4. kat çağrılır
        ----------------------------------------------------------------
        katCagrilari <= "0100"; -- 3. kat
        wait for 20 ns;
        katCagrilari <= "1100"; -- 3 ve 4 kat birlikte

        -- Yukarı hareket + 3. katta durma + kapı açma gözlenir
        wait for 800 ns;
        katCagrilari <= "0000";

        ----------------------------------------------------------------
        -- SENARYO 2 : KAPI AÇIKKEN MOTOR ÇALIŞMAMALI
        ----------------------------------------------------------------
        -- Bu süre boyunca:
        -- doorOpen = 1
        -- motorUp = 0, motorDown = 0 olmalı
        wait for 300 ns;

        ----------------------------------------------------------------
        -- SENARYO 3 : AŞIRI YÜK TESTİ
        ----------------------------------------------------------------
        -- Kapı açıkken aşırı yük verilir
        asiriYuk <= '1';
        wait for 300 ns;

        -- Kapı kapanmamalı
        wait for 200 ns;

        -- Aşırı yük kaldırılır
        asiriYuk <= '0';
        wait for 400 ns;

        ----------------------------------------------------------------
        -- SENARYO 4 : AŞAĞI HAREKET
        ----------------------------------------------------------------
        katCagrilari <= "0001"; -- 1. kat çağrısı
        wait for 600 ns;

        -- Aşağı hareket + 1. katta durma + kapı açma gözlenir
        katCagrilari <= "0000";
        wait for 400 ns;

        ----------------------------------------------------------------
        -- SENARYO 5 : ACİL DURUM
        ----------------------------------------------------------------
        acilDurumButonu <= '1';
        wait for 300 ns;

        -- emergencyLed = 1
        -- motorlar durur
        -- kapı açılır (güvenlik)
        acilDurumButonu <= '0';
        wait for 300 ns;

        ----------------------------------------------------------------
        -- SENARYO 6 : ACİL DURUMDAYKEN ÇAĞRI
        ----------------------------------------------------------------
        katCagrilari <= "1000"; -- 4. kat
        acilDurumButonu <= '1';
        wait for 300 ns;

        -- Asansör hareket etmemeli
        katCagrilari <= "0000";
        acilDurumButonu <= '0';

        ----------------------------------------------------------------
        wait;
    end process;

end Behavioral;