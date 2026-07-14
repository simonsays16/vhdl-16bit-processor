-- Projeto Final - Grupo 17, Guilherme Rodrigues (n 139920), Simao Dias (n 139909), Thais Patricio (n 139923)
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu_unidade_central is
    Port ( 
        A, B           : in STD_LOGIC_VECTOR (15 downto 0);                         -- Origem: Base de Regitsos
        ALU_Sel        : in STD_LOGIC_VECTOR (3 downto 0);                          -- Origem: Instruction Decoder
        ALU_Out        : out STD_LOGIC_VECTOR (15 downto 0);                        -- Destno: Base de Registos
        Zero_Flag, Negative_Flag, Overflow_Flag, CarryOut_Flag : out STD_LOGIC      -- Flags Finais (Destino ??)
    );
end alu_unidade_central;

architecture Behavioral of alu_unidade_central is

    -- Associação às unidades da ALU (nome dos ficheiros)

    component alu_unidade_aritmetica
        Port ( 
            A, B : in STD_LOGIC_VECTOR (15 downto 0); 
            op_art : in STD_LOGIC; 
            Alu_Out : out STD_LOGIC_VECTOR (15 downto 0); 
            Zero_Flag, Negative_Flag, Overflow_Flag, CarryOut_Flag : out STD_LOGIC
        );
    end component;

    component alu_unidade_logica
        Port ( 
            A, B : in STD_LOGIC_VECTOR (15 downto 0);
            op_log: in STD_LOGIC_VECTOR (1 downto 0);
            Alu_Out : out STD_LOGIC_VECTOR (15 downto 0);
            Zero_Flag, Negative_Flag, Overflow_Flag, CarryOut_Flag : out STD_LOGIC
        );
    end component;

    component alu_unidade_deslocamentos
        Port ( 
            op_dsl : in STD_LOGIC_VECTOR (1 downto 0);
            A, B : in STD_LOGIC_VECTOR (15 downto 0);
            ALUOUT : out STD_LOGIC_VECTOR (15 downto 0);
            Zero_Flag, Negative_FLag, CarryOut, Overflow_Flag : out STD_LOGIC
        );
    end component;

    -- Operações Para Cada Unidade
    signal int_op_art : std_logic;
    signal int_op_dsl, int_op_log : std_logic_vector(1 downto 0);

    -- Saídas de Dados das unidades
    signal out_art, out_log, out_dsl : std_logic_vector(15 downto 0);

    -- Saídas de Flags das unidaes (bits: Z, N, O, C)
    signal flags_art, flags_log, flags_dsl : std_logic_vector(3 downto 0);

begin

    -- Onde ficam guardados os resulatdos das Unidades e definir nomes das unidades
    
    U_ART: alu_unidade_aritmetica port map (
        A => A, B => B,
        op_art => int_op_art,
        Alu_Out => out_art,
        Zero_Flag => flags_art(3),
        Negative_Flag => flags_art(2), 
        Overflow_Flag => flags_art(1),
        CarryOut_Flag => flags_art(0)
    );

    U_LOG: alu_unidade_logica port map (
        A => A, B => B,
        op_log => int_op_log,
        Alu_Out => out_log,
        Zero_Flag => flags_log(3),
        Negative_Flag => flags_log(2), 
        Overflow_Flag => flags_log(1),
        CarryOut_Flag => flags_log(0)
    );

    U_DSL: alu_unidade_deslocamentos port map (
        A => A, B => B,
        op_dsl => int_op_dsl,
        ALUOUT => out_dsl,
        Zero_Flag => flags_dsl(3),
        Negative_FLag => flags_dsl(2), 
        Overflow_Flag => flags_dsl(1),
        CarryOut => flags_dsl(0)
    );
    
    -- Mandar operação para unidades e filtrar resultado para apenas da unidade usada
    
    process(ALU_Sel, out_art, out_log, out_dsl, flags_art, flags_log, flags_dsl)
    begin
        -- Redifinir Valores a 0
        ALU_Out <= (others => '0');
        Zero_Flag <= '0';
        Negative_Flag <= '0';
        Overflow_Flag <= '0';
        CarryOut_Flag <= '0';
        int_op_art <= '0';
        int_op_log <= "00";
        int_op_dsl <= "00";

        case ALU_Sel is
            -- Operações relativas à Unidade Aritmética
            -- 0000: ADD
            when "0000" => 
                int_op_art <= '0';         -- Código de operação na unidade respetiva
                ALU_Out    <= out_art;     -- Resultado da unidade respetiva
                -- Flags recebidas da unidaed respetiva
                Zero_Flag <= flags_art(3);
                Negative_Flag <= flags_art(2); 
                Overflow_Flag <= flags_art(1);
                CarryOut_Flag <= flags_art(0);

            -- 0001: SUB
            when "0001" => 
                int_op_art <= '1';
                ALU_Out    <= out_art;
                Zero_Flag <= flags_art(3);
                Negative_Flag <= flags_art(2); 
                Overflow_Flag <= flags_art(1);
                CarryOut_Flag <= flags_art(0);

            -- Unidade Lõgica
            -- 0010: AND
            when "0010" => 
                int_op_log <= "00";
                ALU_Out    <= out_log;
                Zero_Flag <= flags_log(3);
                Negative_Flag <= flags_log(2); 
                Overflow_Flag <= flags_log(1);
                CarryOut_Flag <= flags_log(0);

            -- 0011: OR
            when "0011" => 
                int_op_log <= "01";
                ALU_Out    <= out_log;
                Zero_Flag <= flags_log(3);
                Negative_Flag <= flags_log(2); 
                Overflow_Flag <= flags_log(1);
                CarryOut_Flag <= flags_log(0);

            -- 0100: NOT A
            when "0100" => 
                int_op_log <= "10";
                ALU_Out    <= out_log;
                Zero_Flag <= flags_log(3);
                Negative_Flag <= flags_log(2); 
                Overflow_Flag <= flags_log(1);
                CarryOut_Flag <= flags_log(0);
            
            -- Unidade de Deslocamentos
            -- 0110: Logical Shift Left A
            when "0110" =>
                int_op_dsl <= "00";
                ALU_Out    <= out_dsl;
                Zero_Flag <= flags_dsl(3);
                Negative_Flag <= flags_dsl(2); 
                Overflow_Flag <= flags_dsl(1);
                CarryOut_Flag <= flags_dsl(0);

            -- 1000: Logical Shift Right A
            when "1000" =>
                int_op_dsl <= "01";
                ALU_Out    <= out_dsl;
                Zero_Flag <= flags_dsl(3);
                Negative_Flag <= flags_dsl(2); 
                Overflow_Flag <= flags_dsl(1);
                CarryOut_Flag <= flags_dsl(0);

            -- Operações que não são da ALU define tudo 0
            when others =>
                ALU_Out    <= x"0000";
                Zero_Flag <= '0';
                Negative_Flag <= '0'; 
                Overflow_Flag <= '0'; 
                CarryOut_Flag <= '0';

        end case;
    end process;

end Behavioral;