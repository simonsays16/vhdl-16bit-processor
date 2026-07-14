-- Projeto Final - Grupo 17, Guilherme Rodrigues (n 139920), Simao Dias (n 139909), Thais Patricio (n 139923)
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_processador_binario is
-- Testbench sem portos
end tb_processador_binario;

architecture Behavioral of tb_processador_binario is

    -- Declaração do Processador (Unidade de Controlo)
    component unidade_controlo
        Port (
            Clock, Reset : in STD_LOGIC;
            Instrucao    : in STD_LOGIC_VECTOR(15 downto 0);
            Debug_Output : out STD_LOGIC_VECTOR(15 downto 0) 
        );
    end component;

    -- Sinais Internos
    signal s_Clock        : STD_LOGIC := '0';
    signal s_Reset        : STD_LOGIC := '0';
    signal s_Instrucao    : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
    signal s_Debug_Output : STD_LOGIC_VECTOR(15 downto 0);

    constant CLK_PERIOD : time := 10 ns;

begin

    -- Instanciação do Processador
    uut: unidade_controlo Port Map (
        Clock        => s_Clock,
        Reset        => s_Reset,
        Instrucao    => s_Instrucao,
        Debug_Output => s_Debug_Output
    );

    -- Gerador de Clock
    p_clock: process
    begin
        s_Clock <= '0';
        wait for CLK_PERIOD/2;
        s_Clock <= '1';
        wait for CLK_PERIOD/2;
    end process;

    -- Processo de Teste
    p_stimulus: process
    begin
        report "INICIO DA SIMULACAO";
        
        -- 1. RESET (Ativo a 0)
        s_Reset <= '0'; 
        wait for 20 ns;
        s_Reset <= '1'; 
        wait for CLK_PERIOD; -- Aguarda até ao inicio do ciclo

        -- TESTES DE SOMA (ADD)
        -- Estrutura: Opcode(4) & Rd(3) & I(1) & Op2(8)
        -- NOTA: Os reports são feitos ANTES do clock subir para 
        -- ver o resultado da ALU (o valor que VAI ser escrito).
        report "-- Testes ADD";

        -- CASO 1.1: ADD R1, 10 (Imediato)
        -- Objetivo: Inicializar R1 com 10 (R1 era 0)
        -- Binário: 0000 (ADD) | 001 (R1) | 1 (Imm) | 00001010 (10)
        s_Instrucao <= "0000" & "001" & '1' & "00001010"; 
        wait for 1 ns; -- Pequeno atraso para a ALU calcular
        report "[ADD] R1 = R1 + 10 | Resultado: " & integer'image(to_integer(signed(s_Debug_Output)));
        wait for CLK_PERIOD - 1 ns; -- Completa o resto do ciclo

        -- CASO 1.2: ADD R1, 5 (Imediato)
        -- Objetivo: Somar 5 ao valor atual de R1 (10). R1 deve ficar 15.
        -- Binário: 0000 (ADD) | 001 (R1) | 1 (Imm) | 00000101 (5)
        s_Instrucao <= "0000" & "001" & '1' & "00000101"; 
        wait for 1 ns;
        report "[ADD] R1 = R1 + 5  | Resultado: " & integer'image(to_integer(signed(s_Debug_Output)));
        wait for CLK_PERIOD - 1 ns;

        -- CASO 1.3: ADD R2, 2 (Inicializar R2)
        -- Binário: 0000 (ADD) | 010 (R2) | 1 (Imm) | 00000010 (2)
        s_Instrucao <= "0000" & "010" & '1' & "00000010"; 
        wait for 1 ns;
        report "[ADD] R2 inicializado com 2.";
        wait for CLK_PERIOD - 1 ns;

        -- CASO 1.4: ADD R1, R2 (Registo)
        -- Objetivo: Somar R1 (15) com R2 (2). R1 deve ficar 17.
        -- Binário: 0000 (ADD) | 001 (R1) | 0 (Reg) | 00000 (Lixo) | 010 (Rs2=R2)
        s_Instrucao <= "0000" & "001" & '0' & "00000" & "010"; 
        wait for 1 ns;
        report "[ADD] R1 = R1 + R2 | Resultado: " & integer'image(to_integer(signed(s_Debug_Output)));
        wait for CLK_PERIOD - 1 ns;

        -- TESTES DE SUBTRAÇÃO (SUB)
        report "-- Testes Sub";

        -- CASO 2.1: SUB R1, 7 (Imediato)
        -- Objetivo: Subtrair 7 a R1 (17). R1 deve ficar 10.
        -- Binário: 0001 (SUB) | 001 (R1) | 1 (Imm) | 00000111 (7)
        s_Instrucao <= "0001" & "001" & '1' & "00000111";
        wait for 1 ns;
        report "[SUB] R1 = R1 - 7  | Resultado: " & integer'image(to_integer(signed(s_Debug_Output)));
        wait for CLK_PERIOD - 1 ns;

        -- CASO 2.2: SUB R1, R1 (Zeragem)
        -- Objetivo: Subtrair R1 por ele próprio. R1 deve ficar 0.
        -- Binário: 0001 (SUB) | 001 (R1) | 0 (Reg) | 00000 | 001 (Rs2=R1)
        s_Instrucao <= "0001" & "001" & '0' & "00000" & "001";
        wait for 1 ns;
        report "[SUB] R1 = R1 - R1 | Resultado: " & integer'image(to_integer(signed(s_Debug_Output)));
        wait for CLK_PERIOD - 1 ns;

        -- CASO 2.3: SUB R1, 5 (Resultado Negativo)
        -- Objetivo: 0 - 5 = -5. Testar complemento para 2 e Flag Negativa.
        -- Binário: 0001 (SUB) | 001 (R1) | 1 (Imm) | 00000101 (5)
        s_Instrucao <= "0001" & "001" & '1' & "00000101";
        wait for 1 ns;
        report "[SUB] R1 = 0 - 5   | Resultado: " & integer'image(to_integer(signed(s_Debug_Output)));
        wait for CLK_PERIOD - 1 ns;

        --OPERAÇÕES MEMORIA (Lógica e Memória)
        
        report "-- Testes Deslocamentos e Logica";
        
        -- SETUP: Garantir valores conhecidos para os testes
        -- Reset rápido: R1 = -5 (Load anterior). Vamos somar 10 para ficar 5.
        -- ADD R1, 10
        s_Instrucao <= "0000" & "001" & '1' & "00001010";
        wait for CLK_PERIOD; -- Deixa executar
        report "[SETUP] R1 definido para 5.";

        -- Reset rápido: R2 = 2 (Inicio). Vamos somar 1 para ficar 3.
        -- ADD R2, 1
        s_Instrucao <= "0000" & "010" & '1' & "00000001";
        wait for CLK_PERIOD; -- Deixa executar
        report "[SETUP] R2 definido para 3.";

        -- CASO 4.1: LSL R1 (Shift Left)
        -- R1 = 5 (0101). LSL -> 10 (1010).
        -- Binário: 0110 (LSL) | 001 (R1) | 0 (Ignorado) | 00000000
        s_Instrucao <= "0110" & "001" & '0' & "00000000";
        wait for 1 ns;
        report "[LSL] LSL R1       | Resultado: " & integer'image(to_integer(signed(s_Debug_Output)));
        wait for CLK_PERIOD - 1 ns;

        -- CASO 4.2: LSR R1 (Shift Right)
        -- R1 agora é 10. LSR -> 5.
        -- Binário: 1000 (LSR) | 001 (R1) | 0 (Ignorado) | 00000000
        s_Instrucao <= "1000" & "001" & '0' & "00000000";
        wait for 1 ns;
        report "[LSR] LSR R1       | Resultado: " & integer'image(to_integer(signed(s_Debug_Output)));
        wait for CLK_PERIOD - 1 ns;

        -- CASO 4.3: OR R1, R2
        -- R1=5 (0101), R2=3 (0011). OR -> 7 (0111).
        -- Binário: 0011 (OR) | 001 (R1) | 0 (Reg) | 00000 | 010 (R2)
        s_Instrucao <= "0011" & "001" & '0' & "00000" & "010";
        wait for 1 ns;
        report "[OR]  OR R1, R2    | Resultado: " & integer'image(to_integer(signed(s_Debug_Output)));
        wait for CLK_PERIOD - 1 ns;

        -- CASO 4.4: AND R1, R2
        -- Nota: R1 ficou com 7 no passo anterior. R2=3.
        -- 7 (0111) AND 3 (0011) -> 3 (0011).
        -- Binário: 0010 (AND) | 001 (R1) | 0 (Reg) | 00000 | 010 (R2)
        s_Instrucao <= "0010" & "001" & '0' & "00000" & "010";
        wait for 1 ns;
        report "[AND] AND R1, R2   | Resultado: " & integer'image(to_integer(signed(s_Debug_Output)));
        wait for CLK_PERIOD - 1 ns;

        -- CASO 4.5: NOT R2
        -- R2=3 (...0011). NOT -> -4 (...11100).
        -- Binário: 0100 (NOT) | 010 (R2) | 0 (Ignorado) | 00000000
        s_Instrucao <= "0100" & "010" & '0' & "00000000";
        wait for 1 ns;
        report "[NOT] NOT R2       | Resultado: " & integer'image(to_integer(signed(s_Debug_Output)));
        wait for CLK_PERIOD - 1 ns;
        
        report "-- Testes Memória";

        -- CASO 3.1: STORE R1 (Guardar -5 na memória)
        -- Binário: 1100 (STORE) | 001 (R1) | 1 (Imm=0 offset) | 00000000
        s_Instrucao <= "1100" & "001" & '1' & "00000000";
        wait for CLK_PERIOD; -- Aqui esperamos o ciclo todo porque não há "resultado" da ALU para ver
        report "[MEM] STORE R1     | (Verificar resultado em Load)";

        -- CASO 3.2: LOAD R3, [R1] (Ler -5 da memória)
        -- Binário: 1010 (LOAD) | 001 (R1) | 1 (Imm=0 offset) | 00000000
        -- Vamos fazer LOAD R1 para confirmar que o valor lá está.
        s_Instrucao <= "1010" & "001" & '1' & "00000000";
        wait for 1 ns;
        report "[MEM] LOAD R1      | Resultado: " & integer'image(to_integer(signed(s_Debug_Output)));
        wait for CLK_PERIOD - 1 ns;

        report "FIM DA SIMULACAO";
        wait;
    end process;

end Behavioral;