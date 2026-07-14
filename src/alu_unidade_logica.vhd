-- Projeto Final - Grupo 17, Guilherme Rodrigues (n 139920), Simao Dias (n 139909), Thais Patricio (n 139923)
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity alu_unidade_logica is
    Port ( A, B : in STD_LOGIC_VECTOR (15 downto 0);
           op_log: in STD_LOGIC_VECTOR (1 downto 0);
           Alu_Out : out STD_LOGIC_VECTOR (15 downto 0);
           Zero_Flag, Negative_Flag, Overflow_Flag, CarryOut_Flag : out STD_LOGIC
           );
end alu_unidade_logica;

architecture Behavioral of alu_unidade_logica is

    signal resultado: std_logic_vector (16 downto 0);
    -- resultado é uma variavel temporaria onde guarda o resultado + carry

begin    
  process(A, B, op_log)
    begin
        case op_log is
            when "00" => 
                resultado <= ('0' & A) and ('0' & B);
            when "01" => 
                resultado <= ('0' & A) or ('0' & B);
            when "10" => 
                resultado <= not ('0' & A);
            when others => 
                resultado <= (others => '0'); --garante com que todos valores sejam definidos   
        end case;
    end process;
   
    -- Definição das Flags
    Alu_Out <= resultado(15 downto 0);  -- Resultado Final da Adição e Subtração
    Zero_Flag <= '1' when resultado(15 downto 0) = x"0000" else '0'; -- Zero Flag, quanto resultado(16bits) = 0x0000(16bits)
    Negative_Flag <= resultado(15); -- Negative Flag
    CarryOut_Flag <= '0';
    Overflow_Flag <= '0';
end Behavioral;

