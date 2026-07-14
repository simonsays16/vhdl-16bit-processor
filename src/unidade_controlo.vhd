-- Projeto Final - Grupo 17, Guilherme Rodrigues (n 139920), Simao Dias (n 139909), Thais Patricio (n 139923)
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity unidade_controlo is
    Port (
        Clock, Reset : STD_LOGIC;
        Instrucao : in  STD_LOGIC_VECTOR (15 downto 0);
        Debug_Output : out STD_LOGIC_VECTOR (15 downto 0)
    );
end unidade_controlo;

architecture Behavioral of unidade_controlo is

    -- Associação às unidades da ALU, memoria, banco de registos, mux's e extensor de sinal
    
    component banco_registos
        Port ( Clock, En, Reset : in std_logic;
               Rs1, Rs2 : in std_logic_vector(2 downto 0);
               Data_In  : in std_logic_vector (15 downto 0);
               Data_Out1, Data_Out2 : out std_logic_vector (15 downto 0));
    end component;

    component alu_unidade_central
        Port ( A, B : in STD_LOGIC_VECTOR (15 downto 0);
               ALU_Sel : in STD_LOGIC_VECTOR (3 downto 0);
               ALU_Out : out STD_LOGIC_VECTOR (15 downto 0);
               Zero_Flag, Negative_Flag, Overflow_Flag, CarryOut_Flag : out STD_LOGIC);
    end component;
    
    component unidade_memoria
        port (
        Clock        : in  std_logic; -- Necessário para a escrita (synthesis 5h)
        Inicializar : in  std_logic; -- usa-se um reset para limpar apenas a saida e nao usar o ciclo for
        endereco : in  std_logic_vector(15 downto 0); -- Endereçamento de 16 bits, precisamos de 16 bits para endereçar tudo
        data_in : in  std_logic_vector(15 downto 0); -- Entrada de 16 bits
        Mem_Write_En : in  std_logic; -- Write Enable (1=Escrita, 0=Leitura)
        data_out : out std_logic_vector(15 downto 0)  -- Saída de 16 bits
    );
    end component;

    component extensao_sinal
        Port ( entrada_8bits : in STD_LOGIC_VECTOR (7 downto 0);
               saida_16bits : out STD_LOGIC_VECTOR (15 downto 0));
    end component;
    
    component MUX
        Port ( a : in STD_LOGIC_VECTOR (15 downto 0);
               b : in STD_LOGIC_VECTOR (15 downto 0);
               s : in STD_LOGIC;
               y : out STD_LOGIC_VECTOR (15 downto 0));
    end component;


    --sinais para o banco de registos
    -- 0 para ALU, 1 para Memória vai ser muito util para o MUX para saber se o dado que vai ser escrito num registo provem da memoria (ainda n criado) ou da ALU_out       
    -- sinais para a alu
    -- sinais para a memória
    signal Rs1_Addr, Rs2_Addr : STD_LOGIC_VECTOR (2 downto 0);
    signal opcode, ALU_Sel_UC : STD_LOGIC_VECTOR (3 downto 0);
    signal Imediato_8 : STD_LOGIC_VECTOR (7 downto 0);
    signal reg_data_1_alu_A, reg_data_2, Alu_B, Imediato_16, alu_result, Mem_Out, write_data : STD_LOGIC_VECTOR (15 downto 0);
    signal Sel_Imediato, Reg_Write_En, Mem_to_Reg, Mem_Write_En, Z_Flag, N_Flag, O_Flag, C_Flag : STD_LOGIC; -- vai controlar o mux que vai ter q ser feito 0/1
begin
    -- divisao da instrução por cada componente criado
    opcode   <= Instrucao(15 downto 12);
    Rs1_Addr <= Instrucao(11 downto 9); -- rd é o mesmo que o rs1 como esta dito no enunciado
    Rs2_Addr <= Instrucao(2 downto 0); -- No caso de ser registo (bits 2-0)
    Imediato_8 <= Instrucao(7 downto 0); -- Imediato
    Sel_Imediato <= Instrucao(8);      -- Bit I

    process(opcode) 
    begin
        -- valores por defeito
        Reg_Write_En <= '0';
        Mem_Write_En <= '0';
        Mem_to_Reg <= '0'; -- Valor padrão (ALU)        
        ALU_Sel_UC <= "0000";

        case opcode is
            when "0000" => -- ADD
                ALU_Sel_UC   <= "0000";
                Reg_Write_En <= '1';
            
            when "0001" => -- SUB
                ALU_Sel_UC   <= "0001";
                Reg_Write_En <= '1';

            when "0010" => -- AND
                ALU_Sel_UC   <= "0010";
                Reg_Write_En <= '1';

            when "0011" => -- OR
                ALU_Sel_UC   <= "0011";
                Reg_Write_En <= '1';

            when "0100" => -- NOT
                ALU_Sel_UC   <= "0100";
                Reg_Write_En <= '1';

            when "0110" => -- Shift Left
                ALU_Sel_UC   <= "0110";
                Reg_Write_En <= '1';

            when "1000" => -- Shift Right
                ALU_Sel_UC   <= "1000";
                Reg_Write_En <= '1';

            when "1010" => -- LOAD (Lê da memória para o registo)
                ALU_Sel_UC   <= "0000";
                Reg_Write_En <= '1';
                Mem_Write_En <= '0';
                Mem_to_Reg <= '1'; -- Data a guardar vem da memoria               

            when "1100" => -- STORE (Escreve do registo para a memória)
                ALU_Sel_UC   <= "0000";
                Reg_Write_En <= '0';
                Mem_Write_En <= '1';
                
            when others =>
                -- valores padrão para opcode invalido
                Reg_Write_En <= '0';
                Mem_Write_En <= '0';
                ALU_Sel_UC   <= "0000";
        end case;
    end process;
    
    -- retorno dos resultados
    
    -- Extensor de Sinal
    U_EXT: extensao_sinal port map (entrada_8bits => Imediato_8, saida_16bits => Imediato_16);

    -- mux: Seleciona B da ALU (Registo ou Imediato)
    -- I=1 usa Imediato Estendido senao usa Registo 2.
    U_MUX_ALU: MUX port map (
        a => reg_data_2,
        b => Imediato_16,
        s => Sel_imediato,
        y => alu_B
    );

    -- ALU Central
    U_ALU: alu_unidade_central port map (
        A => reg_data_1_alu_A, 
        B => alu_B,
        ALU_Sel => ALU_Sel_UC,
        ALU_Out => alu_result,
        Zero_Flag => Z_Flag, Negative_Flag => N_Flag, Overflow_Flag => O_Flag, CarryOut_Flag => C_Flag
    );

    -- mux: seleciona se dados a guardar é da ALU ou memoria
    U_MUX_WRITE: MUX port map (
        a => alu_result, --  se Mem_to_Reg = 0 (default ALU)
        b => Mem_Out, -- Mem_to_Reg = 1 (LOAD)
        s => Mem_to_Reg,
        y => write_data
    );

    -- Banco de Registos
    U_REGS: banco_registos port map (
        Clock => Clock,
        En => Reg_Write_En,
        Reset => Reset,
        Rs1 => Rs1_Addr,      -- Endereco de Leitura A e Escrita
        Rs2 => Rs2_Addr,      -- Endereco de Leitura B (para Store ou Op B)
        Data_In => write_data,   -- ENTRADA VEM DO MUX 2
        Data_Out1 => reg_data_1_alu_A,
        Data_Out2 => reg_data_2
    );
    
    U_MEMORIA: unidade_memoria port map(
        Clock => Clock,
        Inicializar => '1',
        endereco => alu_result,
        data_in => reg_data_1_alu_A,
        Mem_Write_En => Mem_Write_En,
        data_out => Mem_Out
    );
    
    Debug_Output <= write_data; -- Usado para Testbench

end Behavioral;