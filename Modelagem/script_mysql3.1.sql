create database pim;
use pim;


CREATE TABLE USUARIO (
    id_usuario INT PRIMARY KEY AUTO_INCREMENT,
    ativo BOOLEAN DEFAULT TRUE,
    data_criacao DATETIME DEFAULT CURRENT_TIMESTAMP,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL, -- senha armazenada como hash (bcrypt, etc)
	telefone VARCHAR(20)
);


CREATE TABLE ENDERECO (
    id_endereco INT PRIMARY KEY AUTO_INCREMENT,
    id_usuario INT NOT NULL,
    cep VARCHAR(8),
    cidade VARCHAR(100),
    estado CHAR(2),
    FOREIGN KEY (id_usuario) REFERENCES USUARIO(id_usuario) ON DELETE CASCADE
);


CREATE TABLE ADMINISTRADOR (
    id_adm INT PRIMARY KEY,
    nivel_acesso ENUM('moderador', 'operacional', 'super_admin') NOT NULL,
    FOREIGN KEY (id_adm) REFERENCES USUARIO(id_usuario) ON DELETE CASCADE
);


CREATE TABLE ACAO_ADMIN (
    id_acao INT PRIMARY KEY AUTO_INCREMENT,
    id_admin INT NOT NULL,
    acao VARCHAR(100) NOT NULL,
    entidade VARCHAR(50) NOT NULL,
    id_entidade INT,
    descricao TEXT,
    data_acao DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_admin) REFERENCES ADMINISTRADOR(id_adm)
);


CREATE TABLE CLIENTE (
    id_cliente INT PRIMARY KEY,
    FOREIGN KEY (id_cliente) REFERENCES USUARIO(id_usuario) ON DELETE CASCADE
);


CREATE TABLE TECNICO (
    id_tecnico INT PRIMARY KEY,
    disponibilidade ENUM('manha', 'tarde', 'noite') NOT NULL,
	FOREIGN KEY (id_tecnico) REFERENCES USUARIO(id_usuario) ON DELETE CASCADE
);


CREATE TABLE SERVICO (
    id_servico INT PRIMARY KEY AUTO_INCREMENT,
    id_admin_criacao INT,
    data_criacao DATETIME DEFAULT CURRENT_TIMESTAMP,
    ativo BOOLEAN DEFAULT TRUE,
    nome VARCHAR(100) NOT NULL UNIQUE,
    FOREIGN KEY (id_admin_criacao) REFERENCES ADMINISTRADOR(id_adm)
);


CREATE TABLE TECNICO_SERVICO (
    id_tecnico INT,
    id_servico INT,
    PRIMARY KEY (id_tecnico, id_servico),
    FOREIGN KEY (id_tecnico) REFERENCES TECNICO(id_tecnico) ON DELETE CASCADE,
    FOREIGN KEY (id_servico) REFERENCES SERVICO(id_servico) ON DELETE CASCADE
);


CREATE TABLE STATUS (
    id_status INT PRIMARY KEY AUTO_INCREMENT,
    tipo VARCHAR(50) NOT NULL, -- ex: chamado, pagamento, avaliacao
    nome VARCHAR(50) NOT NULL,
    UNIQUE(tipo, nome)
);


INSERT INTO STATUS (tipo, nome) VALUES
('chamado', 'solicitado'),
('chamado', 'aceito'),
('chamado', 'recusado'),
('chamado', 'em_analise'),
('chamado', 'em_reparo'),
('chamado', 'finalizado'),
('chamado', 'cancelado'),

('pagamento', 'pendente'),
('pagamento', 'retido'),
('pagamento', 'liberado'),
('pagamento', 'cancelado'),

('avaliacao', 'ativa'),
('avaliacao', 'oculta'),
('avaliacao', 'removida');


CREATE TABLE CHAMADO (
    id_chamado INT PRIMARY KEY AUTO_INCREMENT,
    id_cliente INT NOT NULL,
    id_tecnico INT,
    id_servico INT NOT NULL,
    id_status INT NOT NULL,
    descricao_problema TEXT NOT NULL,
    id_admin_responsavel INT NULL,
    valor_orcamento DECIMAL(10, 2) CHECK (valor_orcamento >= 0),
    prazo_estimado DATE,
    data_abertura DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_conclusao DATETIME,
    FOREIGN KEY (id_cliente) REFERENCES CLIENTE(id_cliente) ON DELETE CASCADE,
    FOREIGN KEY (id_tecnico) REFERENCES TECNICO(id_tecnico) ON DELETE SET NULL,
    FOREIGN KEY (id_servico) REFERENCES SERVICO(id_servico) ON DELETE RESTRICT,
    FOREIGN KEY (id_admin_responsavel) REFERENCES ADMINISTRADOR(id_adm),
    FOREIGN KEY (id_status) REFERENCES STATUS(id_status)
);


CREATE TABLE HISTORICO_CHAMADO (
    id_historico_chamado INT PRIMARY KEY AUTO_INCREMENT,
    id_chamado INT NOT NULL,
    id_usuario_acao INT,
    id_status INT,
    data_atualizacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_chamado) REFERENCES CHAMADO(id_chamado) ON DELETE CASCADE,
    FOREIGN KEY (id_usuario_acao) REFERENCES USUARIO(id_usuario),
    FOREIGN KEY (id_status) REFERENCES STATUS(id_status)
);
    
    
CREATE TABLE MENSAGEM (
    id_mensagem INT PRIMARY KEY AUTO_INCREMENT,
    conteudo TEXT NOT NULL,
    data_envio DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_remetente INT NULL,
    id_destinatario INT NULL,
    id_chamado INT NOT NULL,
    lida BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (id_chamado) REFERENCES CHAMADO(id_chamado) ON DELETE CASCADE,
    FOREIGN KEY (id_remetente) REFERENCES USUARIO(id_usuario) ON DELETE SET NULL,
    FOREIGN KEY (id_destinatario) REFERENCES USUARIO(id_usuario) ON DELETE SET NULL
);


CREATE TABLE PAGAMENTO (
    id_pagamento INT PRIMARY KEY AUTO_INCREMENT,
    id_chamado INT NOT NULL,
    id_admin_acao INT,
    id_status INT NOT NULL,
    valor_total DECIMAL(10, 2) NOT NULL CHECK (valor_total >= 0),
    metodo_pagamento VARCHAR(50),
    data_pagamento DATETIME DEFAULT CURRENT_TIMESTAMP,
    data_liberacao DATETIME,
    FOREIGN KEY (id_chamado) REFERENCES CHAMADO(id_chamado) ON DELETE CASCADE,
    FOREIGN KEY (id_admin_acao) REFERENCES ADMINISTRADOR(id_adm),
    FOREIGN KEY (id_status) REFERENCES STATUS(id_status)
);


CREATE TABLE AVALIACAO (
    id_avaliacao INT PRIMARY KEY AUTO_INCREMENT,
    id_chamado INT NOT NULL UNIQUE,
    id_cliente INT NOT NULL,
    id_tecnico INT NOT NULL,
    id_admin_mod INT NULL,
    id_status INT,
    nota INT NOT NULL CHECK (nota BETWEEN 1 AND 5),
    comentario TEXT,
    data_avaliacao DATETIME DEFAULT CURRENT_TIMESTAMP,
    data_modificacao DATETIME,
    FOREIGN KEY (id_chamado) REFERENCES CHAMADO(id_chamado) ON DELETE CASCADE,
    FOREIGN KEY (id_cliente) REFERENCES CLIENTE(id_cliente) ON DELETE CASCADE,
    FOREIGN KEY (id_tecnico) REFERENCES TECNICO(id_tecnico) ON DELETE CASCADE,
    FOREIGN KEY (id_admin_mod) REFERENCES ADMINISTRADOR(id_adm),
    FOREIGN KEY (id_status) REFERENCES STATUS(id_status)
);


CREATE INDEX idx_usuario_nome ON USUARIO(nome);

CREATE INDEX idx_endereco_usuario ON ENDERECO(id_usuario);

CREATE INDEX idx_endereco_localizacao ON ENDERECO(cidade, estado);

CREATE INDEX idx_chamado_cliente_status ON CHAMADO(id_cliente, id_status);

CREATE INDEX idx_chamado_tecnico ON CHAMADO(id_tecnico);

CREATE INDEX idx_pagamento_status ON PAGAMENTO(id_status);

CREATE INDEX idx_mensagem_chamado ON MENSAGEM(id_chamado);

CREATE INDEX idx_mensagem_remetente_destinatario ON MENSAGEM(id_remetente, id_destinatario);

CREATE INDEX idx_avaliacao_tecnico_nota ON AVALIACAO(id_tecnico, nota);