-- Projeto Final - Grupo 17, Guilherme Rodrigues (n 139920), Simao Dias (n 139909), Thais Patricio (n 139923)
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity unidade_memoria is
    port (
        Clock        : in  std_logic; -- Necessário para a escrita
        Inicializar  : in  std_logic; -- Reset global
        endereco     : in  std_logic_vector(15 downto 0);
        data_in      : in  std_logic_vector(15 downto 0);
        Mem_Write_En : in  std_logic;
        data_out     : out std_logic_vector(15 downto 0)
    );
end entity;

architecture Behavioral of unidade_memoria is 
    -- Mudamos a organização interna para 32768 palavras de 16 bits (Total 64KB).
    -- Isto permite ao Vivado inferir Block RAM (BRAM) automaticamente porque fazemos apenas 1 escrita por clock.
    type ram_type is array (0 to 32767) of std_logic_vector(15 downto 0);
    
    signal RAM : ram_type := (others => x"0000");

begin

    -- Processo de escrita sincrono (Clock)
    process(Clock)
    begin
        if rising_edge(Clock) then
            -- O reset da memória RAM é removido para permitir inferência de BRAM. 
            -- Resetar 64KB num ciclo consome demasiados recursos.
            
            if (Mem_Write_En = '1') then
                -- Usamos 'endereco(15 downto 1)' para obter o índice da palavra de 16 bits.
                -- Isto descarta o bit 0, alinhando automaticamente o acesso a 16 bits (word aligned).
                -- Ex: Endereço 0 e 1 acedem ao índice 0. Endereço 2 e 3 acedem ao índice 1.
                RAM(to_integer(unsigned(endereco(15 downto 1)))) <= data_in;
            end if;
        end if;
    end process;

    -- Leitura assincrona
    process(endereco, RAM, Inicializar)
        variable addr_idx : integer;
    begin
        -- Conversão do endereço de byte para índice de palavra 
        addr_idx := to_integer(unsigned(endereco(15 downto 1)));
        
        if (Inicializar = '0') then
             data_out <= (others => '0');
        else
            -- Proteção de leitura (embora 15 bits caibam sempre em 32767)
            if addr_idx <= 32767 then
                data_out <= RAM(addr_idx);
            else
                data_out <= (others => '0');
            end if;
        end if;
    end process;

end architecture;