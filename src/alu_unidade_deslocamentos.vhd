-- Projeto Final - Grupo 17, Guilherme Rodrigues (n 139920), Simao Dias (n 139909), Thais Patricio (n 139923)
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.std_logic_unsigned.ALL;
use IEEE.numeric_std.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity alu_unidade_deslocamentos is
    Port ( op_dsl : in STD_LOGIC_VECTOR (1 downto 0);
           A, B : in STD_LOGIC_VECTOR (15 downto 0);
           ALUOUT : out STD_LOGIC_VECTOR (15 downto 0);
           Zero_Flag, Negative_FLag, CarryOut, Overflow_Flag : out STD_LOGIC
           );
end alu_unidade_deslocamentos;

architecture Behavioral of alu_unidade_deslocamentos is
        signal resultado : std_logic_vector (16 downto 0);  
        -- resultado e uma variavel temporaria onde guarda o resultado + carry

begin
    process (A, B, op_dsl)
    begin
        case op_dsl is
            when "00" =>
                resultado <= (std_logic_vector(shift_left(unsigned(('0' & A)), 1))); -- Logical Shift Left A de 1 bit
            when "01" =>
                resultado <= (std_logic_vector(shift_right(unsigned(('0' & A)), 1))) ; -- Logical Shift Right A de 1 bit
            when others =>
                resultado <= (others => '0'); -- Se ALU_sel não tiver valor sai zero
        end case;     
    end process;
    ALUOUT <= resultado(15 downto 0); 
    Zero_Flag <= '1' when resultado(15 downto 0) = x"0000" else '0';
    Negative_Flag <= resultado(15);
    Overflow_Flag <= '0'; -- Overflow Flag sempre 0
    CarryOut <= resultado(16);
end Behavioral;
