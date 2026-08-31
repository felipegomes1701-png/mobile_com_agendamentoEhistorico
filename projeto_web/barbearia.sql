create database barbearia
 
use barbearia

CREATE TABLE cliente (
    id_cliente INT IDENTITY(1,1) PRIMARY KEY, -- IDENTITY(1,1): gera valores automaticamente, começando em 1 e incrementando de 1 em 1 a cada novo registro.
    nome VARCHAR(100) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    telefone VARCHAR(20),
    email VARCHAR(100) UNIQUE,
	-- Novo campo de senha com validação de tamanho
    senha VARCHAR(255) NOT NULL CHECK (LEN(senha) >= 6),
    -- Novo campo de data de nascimento
    data_nascimento DATE NOT NULL,
    data_cadastro DATE DEFAULT GETDATE(), -- Armazena a data em que o cliente foi cadastrado. O DEFAULT GETDATE() define automaticamente a data atual do sistema no momento da inserção.
    saldo_de_pontos INT DEFAULT 0  -- Armazena a quantidade de pontos acumulados pelo cliente (ex: programa de fidelidade). O DEFAULT 0 define que todo novo cliente começa sem pontos.
);

select * from cliente


CREATE TABLE especialidade (
    id_especialidade INT IDENTITY(1,1) PRIMARY KEY,
    descricao VARCHAR(100) 
);


SELECT * FROM especialidade;

CREATE TABLE funcionario (
    id_funcionario INT IDENTITY(1,1) PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    telefone VARCHAR(20),
    cpf CHAR(11) NOT NULL UNIQUE,
    id_especialidade INT,  -- Campo que armazena o código da especialidade do funcionário. Deve ter o mesmo tipo do campo correspondente na tabela 'especialidade'.
    
    CONSTRAINT fk_funcionario_especialidade -- Define uma chave estrangeira (FOREIGN KEY).
        FOREIGN KEY (id_especialidade)-- Garante que o valor inserido em 'id_especialidade' exista na tabela 'especialidade'.
        REFERENCES especialidade(id_especialidade) -- Evita inconsistência de dados (ex: funcionário com especialidade inexistente).

);

SELECT * FROM funcionario;


CREATE TABLE agendamento(
	id_agendamento INT IDENTITY(1,1) PRIMARY KEY,
	 data_hora datetime,
	 status varchar (20) ,
	 id_cliente INT,  
    
    CONSTRAINT fk_agendamento_cliente 
        FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente) ,

		 id_funcionario INT,  
    
    CONSTRAINT fk_agendamento_funcionario 
        FOREIGN KEY (id_funcionario)
        REFERENCES funcionario(id_funcionario) 

	
);

SELECT * FROM  agendamento;


CREATE TABLE servico(
	id_servico INT IDENTITY(1,1) PRIMARY KEY,
	  descricao VARCHAR(100),
	  preco dec(10,2) default 0.00,
	  pontos  INT



);

SELECT * FROM  servico;

CREATE TABLE pedido(
	id_agendamento INT,  
    
    CONSTRAINT fk_pedido_agendamento
        FOREIGN KEY (id_agendamento)
        REFERENCES agendamento(id_agendamento) ,

		id_servico INT,  
    
    CONSTRAINT fk_pedido_servico
        FOREIGN KEY (id_servico)
        REFERENCES servico(id_servico),

		valor dec (10,2) 


);

SELECT * FROM pedido;

CREATE TABLE agendamento_servico(
		id_agendamento INT,  
    
    CONSTRAINT fk_agendamento_servico_agendamento
        FOREIGN KEY (id_agendamento)
        REFERENCES agendamento(id_agendamento) ,

		id_servico INT,  
    
    CONSTRAINT fk_agendamento_servico_servico
        FOREIGN KEY (id_servico)
        REFERENCES servico(id_servico),

);

SELECT * FROM agendamento_servico;

ALTER TABLE cliente ADD senha VARCHAR(255) NOT NULL
    CONSTRAINT CK_cliente_senha
    CHECK (LEN(senha) >= 6);

ALTER TABLE cliente
ADD data_nascimento DATE NOT NULL;