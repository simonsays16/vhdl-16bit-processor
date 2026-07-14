-- Projeto Final - Grupo 17, Guilherme Rodrigues (n 139920), Simao Dias (n 139909), Thais Patricio (n 139923)

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity extensao_sinal is
    Port ( 
        entrada_8bits  : in  STD_LOGIC_VECTOR (7 downto 0);
        saida_16bits   : out STD_LOGIC_VECTOR (15 downto 0)
    );
end extensao_sinal;

architecture Behavioral of extensao_sinal is
begin 
    -- passa a ter 16 bits para entrar na ALU. o funcionamento é simples o q ele faz é primeiro
    -- mete os bits de 15 a 8 todos iguais ao mais significativo de modo a respeitar o complemento para 2
    -- depois junta se isso com os bits anteriores (concatenação &)        
    saida_16bits <= (15 downto 8 => entrada_8bits(7)) & entrada_8bits;
end Behavioral;
