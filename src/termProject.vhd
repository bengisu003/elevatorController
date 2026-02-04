library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity termProject is
    Port (
        ----------------- girdiler
        clock : in std_logic;
        reset : in std_logic;
        
        katCagrilari : in std_logic_vector(3 downto 0);
        kabinCagrilari : in std_logic_vector(3 downto 0);
        
        asiriYuk : in std_logic;
        acilDurumButonu : in std_logic;
        
        ------------------ ciktilar
        --motor yonu
        motorUp : out std_logic;
        motorDown : out std_logic;
        --motorStop : out std_logic;
        
        --kapi durumu
        doorOpen : out std_logic;
        doorClose : out std_logic;
        
        --mevcut kat durumu
        currentFloor : out std_logic_vector(1 downto 0);
        
        -- guvenlik acil durum ledi
        emergencyLed : out std_logic   
    
     );
end termProject;




architecture Behavioral of termProject is

------------ FSM DURUMLARI --------------
    type stateType is (     -- type -> yeni veri tipi yarattım alacagi degerler asagidaki durumlar
        bekleme,               -- asansör bekliyor
        yukariHareket,         -- yukari gidiyor
        asagiHareket,          -- asagi gidiyor
        kataUlasti,            --katı buldu
        kapiAciliyor,   -- kapı açılma süresi
        kapiAcikDurumu,        -- kapı aciliyor
        kapiKapaniyor,  -- kapi kapanma süresi
       ---- kapiKapaliDurumu,      -- kapi kapaniyor
        acilDurumu             -- acillll    
    );
    signal mevcutDurum, gelecekDurum : stateType := bekleme;
    --FSM mevcut durumu ve gelecek durumu
    signal oncekiDurum : stateType := bekleme; 
    
    
    
   
   
    
------------ Asansörün hangi katta bulundugu ile ilgili sinyaller
    signal mevcutKat : integer range 1 to 4 := 1;
    signal gidecegiHedefKat : integer range 1 to 4 := 1;
    
    
    
-----FCFS/CAGRI YONETIMI sinyalleri
    signal cagriHafizasi : std_logic_vector(3 downto 0) := (others => '0');
    signal tumCagrilar : std_logic_vector(3 downto 0);
    ----signal oncekiTumCagrilar : std_logic_vector(3 downto 0) := (others => '0');
    signal hedefAktif : std_logic := '0';
   
    
   
-----  kapı zaman sinyalleri
    signal zamanSayaci : integer := 0;
    signal katSayaci : integer := 0;
    
    constant kapiAcmaSuresi : integer := 10;
    constant kapiAcikKalmaSuresi : integer := 30;
    constant kapiKapanmaSuresi : integer := 10;
    constant katGecmeSuresi : integer := 5;
   


begin
    
    tumCagrilar <= katCagrilari or kabinCagrilari ;



    ------------------------ onceki cagrilari tutuyorum
    process(clock, reset)
    begin
        if reset = '1' then
            cagriHafizasi <= (others => '0');
        elsif rising_edge(clock) then
            cagriHafizasi <= cagriHafizasi or tumCagrilar;

            if mevcutDurum = kapiAcikDurumu then
                cagriHafizasi(mevcutKat-1) <= '0';
            end if;
        end if;
    end process;





    
    
    
--------------------------------- FCFS hedef secimi yapıcak
    process(clock, reset)
    begin
        if reset = '1' then
            hedefAktif <= '0';
        elsif rising_edge(clock) then
            if hedefAktif = '0' then
                for i in 0 to 3 loop
                    if cagriHafizasi(i) = '1' then
                        gidecegiHedefKat <= i + 1;
                        hedefAktif <= '1';
                        exit;
                    end if;
                end loop;
            elsif mevcutDurum = kapiAcikDurumu then
                hedefAktif <= '0';
            end if;
        end if;
    end process;
   
 
        
         

    -- FSM NİN HAFIZASI olmasa durumlar clocksuz gerçekleşirdi
    -- Asansörün durum hafizasinin isleyisi
    process(clock,reset)
    begin
        if reset = '1' then
            mevcutDurum <= bekleme;
            oncekiDurum <= bekleme;
        elsif rising_edge(clock) then 
            oncekiDurum <= mevcutDurum;
            mevcutDurum <= gelecekDurum;
            
        end if;
    end process;
    
    
    
    
    
    ---- hareket mekanizmasi
    
process(mevcutDurum, hedefAktif, mevcutKat, gidecegiHedefKat,
         asiriYuk, acilDurumButonu, zamanSayaci)
begin
   gelecekDurum <= mevcutDurum;
        
   case mevcutDurum is

    when bekleme =>
    
        if acilDurumButonu = '1'  then
            gelecekDurum <= acilDurumu;
            
        elsif hedefAktif = '1' then
            if gidecegiHedefKat > mevcutKat then
                gelecekDurum <= yukariHareket;
                
            elsif gidecegiHedefKat < mevcutKat then
                gelecekDurum <= asagiHareket;
                
            else
                gelecekDurum <= kataUlasti;
            end if;
        end if;



     when yukariHareket | asagiHareket =>
                if mevcutKat = gidecegiHedefKat then
                    gelecekDurum <= kataUlasti;
                end if;
    

    when kataUlasti =>
        gelecekDurum <= kapiAciliyor;
        

    when kapiAciliyor =>
        if zamanSayaci >= kapiAcmaSuresi then
            gelecekDurum <= kapiAcikDurumu;
        end if;
        

    when kapiAcikDurumu =>
        if zamanSayaci >= kapiAcikKalmaSuresi and asiriYuk = '0' then
            gelecekDurum <= kapiKapaniyor;
        end if;


    when kapiKapaniyor =>
        if zamanSayaci >= kapiKapanmaSuresi then
            gelecekDurum <= bekleme;
        end if;


    when acilDurumu =>
        if acilDurumButonu = '0'  then
            gelecekDurum <= bekleme;
        end if;
        
        
    when others =>
        gelecekDurum <= bekleme;
       
  end case;

end process;  
    
   
   
   
   
     ---------------------- zaman sayacı
     
    process(clock, reset)
    begin
        if reset='1' then
            zamanSayaci <= 0;
        elsif rising_edge(clock) then
            if mevcutDurum /= gelecekDurum then
                zamanSayaci <= 0;
            else
                zamanSayaci <= zamanSayaci + 1 ;
            end if;
        end if;
    end process;
            
             
   
     ----------------- KAT GEÇİŞİ
    process(clock, reset)
    begin
        if reset='1' then
            mevcutKat <= 1;
            katSayaci <= 0;
        elsif rising_edge(clock) then
            if mevcutDurum = yukariHareket then
                if katSayaci = katGecmeSuresi then
                    mevcutKat <= mevcutKat + 1;
                    katSayaci <= 0;
                else
                    katSayaci <= katSayaci + 1;
                end if;
            elsif mevcutDurum = asagiHareket then
                if katSayaci = katGecmeSuresi  then
                    mevcutKat <= mevcutKat - 1;
                    katSayaci <= 0;
                else
                    katSayaci <= katSayaci + 1;
                end if;
            else
                katSayaci <= 0;
            end if;
        end if;
    end process;

    currentFloor <= std_logic_vector(to_unsigned(mevcutKat-1,2));
    
    
    
    
    
    
    
 -- FSM OUTPUTS
    -------------------------------------------------
    process(mevcutDurum)
    begin
        motorUp      <= '0';
        motorDown    <= '0';
        doorOpen     <= '0';
        doorClose    <= '1';
        emergencyLed <= '0';

        case mevcutDurum is
            when yukariHareket => 
                motorUp <= '1';
                
            when asagiHareket  => 
                motorDown <= '1';
                
            when kapiAciliyor | kapiAcikDurumu  =>
                doorOpen <= '1';
                doorClose <= '0';
                     
            when acilDurumu    => 
                emergencyLed <= '1';
                doorOpen <= '1';
                doorClose <= '0';
                
                
            when others        => 
                null;
        end case;
    end process;

end Behavioral;
