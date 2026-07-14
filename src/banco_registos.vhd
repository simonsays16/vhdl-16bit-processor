-- Projeto Final - Grupo 17, Guilherme Rodrigues (n 139920), Simao Dias (n 139909), Thais Patricio (n 139923)
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity banco_registos is
    Port ( 
        Clock, En, Reset : in std_logic;
        Rs1, Rs2         : in std_logic_vector(2 downto 0); 
        Data_In          : in std_logic_vector (15 downto 0); 
        Data_Out1        : out std_logic_vector (15 downto 0); 
        Data_Out2        : out std_logic_vector (15 downto 0) 
    );
end banco_registos;

architecture Behavioral of banco_registos is
    
    component reg16bits
        port ( Clock, En, Reset : in std_logic;
               reg16bits_In : in std_logic_vector (15 downto 0);
               reg16bits_Out : out std_logic_vector (15 downto 0));
    end component;

    signal reg_enables : std_logic_vector(7 downto 0);
    type output_array_reg is array (0 to 7) of std_logic_vector(15 downto 0);
    signal reg_outs : output_array_reg;

begin
    process(Rs1,En)
    begin
        -- Primeiro, desativa todos
        reg_enables <= (others => '0');
        
        -- Se a escrita estiver ativa, ativa apenas o registo selecionado
        if (En = '1') then
            case Rs1 is
                when "000" => reg_enables(0) <= '1';
                when "001" => reg_enables(1) <= '1';
                when "010" => reg_enables(2) <= '1';
                when "011" => reg_enables(3) <= '1';
                when "100" => reg_enables(4) <= '1';
                when "101" => reg_enables(5) <= '1';
                when "110" => reg_enables(6) <= '1';
                when "111" => reg_enables(7) <= '1';
                when others => reg_enables <= (others => '0');
            end case;
        end if;
    end process;


    gen_regs: for i in 0 to 7 generate
        reg: reg16bits port map (
            Clock => Clock, 
            En => reg_enables(i), 
            Reset => Reset, 
            reg16bits_In => Data_In, 
            reg16bits_Out => reg_outs(i)
        );
    end generate;
    
    Data_Out1 <= reg_outs(to_integer(unsigned(Rs1)));
    Data_Out2 <= reg_outs(to_integer(unsigned(Rs2)));

end Behavioral;