-- Projeto Final - Grupo 17, Guilherme Rodrigues (n 139920), Simao Dias (n 139909), Thais Patricio (n 139923)
library IEEE;
use IEEE.std_logic_1164.all;

entity reg16bits is
    port(Clock, En, Reset : in std_logic; -- Clock ativo na transicao ascendente, Enable ativo a 1, Reset ativo a 0
        reg16bits_In : in std_logic_vector(15 downto 0); -- Entrada de dados para escrever no registo
        reg16bits_Out : out std_logic_vector(15 downto 0)); -- Saida de dados de leitura do registo
end entity;

architecture Behavioral of reg16bits is

begin
    -- As linhas de codigo VHDL, dentro de um process, são executadas de forma sequencial, ao contrario do funcionamento do hardware em que todos os sinais eletricos se propagam em paraleo.
    -- Os sinais mencionados como argumentos do process, sao aqueles a que o hardware reage, sempre que seja sentida alguma alteracao.
    -- Neste caso, o hardware gerado pelo process ficara atento a alteracao de valores no sinal de relogio e no sinal de reset, que coloca o registo a zeros
    reg16bits_Proc : process (Clock, Reset) -- Lista de sensibilidades: Clock, Reset
    begin
        if (Reset = '0') then -- como o Reset e ativo a 0, se o colocarmos a 0 estamos a mandar escrever zeros no registo
            reg16bits_Out <= x"0000"; -- Faz reset ao registo, de forma assincrona pois nao depende do sinal de relogio. Neste caso o Reset e mais prioritario que o sinal de relogio
        elsif (Clock'event and Clock='1') then -- Quando houver uma transicao ascendente (na onda quadrada) do sinal de relogio
            if (En = '1') then -- se o enable estiver ativo (1),
            reg16bits_Out <= reg16bits_In; -- os 16 bits colocados a entrada do registo sao escritos e guardados no registo ate que sejam apagados ou reescritos
            end if;
        end if;
    end process;
end Behavioral;