-- Projeto Final - Grupo 17, Guilherme Rodrigues (n 139920), Simao Dias (n 139909), Thais Patricio (n 139923)
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity MUX is
Port ( a : in STD_LOGIC_VECTOR (15 downto 0);
    b : in STD_LOGIC_VECTOR (15 downto 0);
    s : in STD_LOGIC;
    y : out STD_LOGIC_VECTOR (15 downto 0));
end MUX;

architecture Behavioral of MUX is
    begin
        with (s) select
        y <= a when '0',
        b when '1',
        x"0000" when others;
end Behavioral; 
