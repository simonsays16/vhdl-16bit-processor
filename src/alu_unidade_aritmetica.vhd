-- Projeto Final - Grupo 17, Guilherme Rodrigues (n 139920), Simao Dias (n 139909), Thais Patricio (n 139923)
library IEEE; 
use IEEE.STD_LOGIC_1164.ALL; 
use IEEE.STD_LOGIC_UNSIGNED.ALL; 
use IEEE.NUMERIC_STD.ALL; 

entity alu_unidade_aritmetica is 

    Port ( A, B : in STD_LOGIC_VECTOR (15 downto 0); 
           op_art : in STD_LOGIC; 
           Alu_Out : out STD_LOGIC_VECTOR (15 downto 0); 
           Zero_Flag, Negative_Flag, Overflow_Flag, CarryOut_Flag : out STD_LOGIC
           );
end alu_unidade_aritmetica; 

architecture Behavioral of alu_unidade_aritmetica is 

    signal resultado: std_logic_vector (16 downto 0); 
    -- resultado é uma variavel temporaria onde guarda o resultado + carry 
    signal neg_B, xor_ent: std_logic_vector (15 downto 0);   
    -- neg_B é uma viariável para guardar o B de subtrações.  
    -- xor_ent é utilizado para definir se o neg_B será o negativo de B ou não, dependendo da operação  

begin 
    xor_ent <= (others => op_art); 
    neg_B <= B xor xor_ent; 
    resultado <= ('0' & A) + ('0' & neg_B) + op_art; -- Adição e Subtração 

    -- Definição das Flags 
    Alu_Out <= resultado(15 downto 0);  -- Resultado Final da Adição e Subtração 
    Zero_Flag <= '1' when resultado(15 downto 0) = x"0000" else '0'; -- Zero Flag, quanto resultado(16bits) = 0x0000(16bits) 
    Negative_Flag <= resultado(15); -- Negative Flag 
    CarryOut_Flag <= resultado(16); -- CarryOut Flag 
    Overflow_Flag <= '1' when (A(15) = neg_B(15)) and (resultado(15) = not A(15)) else '0'; -- Overflow Flag, quando soma de dois positivos dá um negativo e vice versa 

end Behavioral; 