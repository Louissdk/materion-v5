-- =============================================================
-- MATERION — Migration completa para Supabase
-- Execute este script no SQL Editor do Supabase (em ordem)
-- =============================================================

-- ─── 1. TIPOS ENUM ────────────────────────────────────────────

CREATE TYPE perfil_usuario AS ENUM (
  'Admin', 'Comprador', 'Gerente', 'Almoxarife', 'Producao', 'Visualizador'
);

CREATE TYPE occ_status AS ENUM (
  'Rascunho', 'Enviada', 'Em Negociação', 'Respondida',
  'Aprovada', 'Comprada', 'Em Produção', 'Em Rota', 'Recebida', 'Finalizada'
);

CREATE TYPE prioridade_enum AS ENUM ('Baixa', 'Normal', 'Alta', 'Urgente');

CREATE TYPE frequencia_enum AS ENUM (
  'diario', 'semanal', 'quinzenal', 'mensal', 'dia_semana'
);

CREATE TYPE movimentacao_tipo AS ENUM (
  'Entrada', 'Saída', 'Transferência', 'Ajuste', 'Consumo'
);

-- ─── 2. TABELAS BASE (sem dependências) ───────────────────────

CREATE TABLE public.usuarios (
  id          SERIAL PRIMARY KEY,
  nome        TEXT NOT NULL,
  username    TEXT NOT NULL,
  senha_hash  TEXT NOT NULL,
  perfil      perfil_usuario NOT NULL DEFAULT 'Visualizador',
  ativo       BOOLEAN NOT NULL DEFAULT true,
  foto        TEXT,
  permissoes  JSONB,
  ultimo_login TIMESTAMP,
  created_at  TIMESTAMP NOT NULL DEFAULT now(),
  updated_at  TIMESTAMP NOT NULL DEFAULT now(),
  CONSTRAINT usuarios_username_unique UNIQUE (username)
);

CREATE TABLE public.fornecedores (
  id              SERIAL PRIMARY KEY,
  razao_social    TEXT,
  nome_fantasia   TEXT,
  cnpj            TEXT,
  email           TEXT,
  telefone        TEXT,
  whatsapp        TEXT,
  endereco        TEXT,
  numero          TEXT,
  complemento     TEXT,
  bairro          TEXT,
  cidade          TEXT,
  estado          TEXT,
  cep             TEXT,
  situacao_receita TEXT,
  observacoes     TEXT,
  contato_nome    TEXT,
  contato_email   TEXT,
  contato_cargo   TEXT,
  contato_telefone TEXT,
  ativo           BOOLEAN NOT NULL DEFAULT true,
  foto            TEXT,
  created_at      TIMESTAMP NOT NULL DEFAULT now(),
  updated_at      TIMESTAMP NOT NULL DEFAULT now(),
  CONSTRAINT fornecedores_cnpj_unique UNIQUE (cnpj)
);

CREATE TABLE public.setores (
  id           SERIAL PRIMARY KEY,
  nome         TEXT NOT NULL,
  codigo       TEXT NOT NULL,
  responsavel  TEXT,
  localizacao  TEXT,
  observacoes  TEXT,
  ativo        BOOLEAN NOT NULL DEFAULT true,
  created_at   TIMESTAMP NOT NULL DEFAULT now(),
  updated_at   TIMESTAMP NOT NULL DEFAULT now(),
  CONSTRAINT setores_codigo_unique UNIQUE (codigo)
);

CREATE TABLE public.templates (
  id           SERIAL PRIMARY KEY,
  nome         TEXT NOT NULL,
  descricao    TEXT,
  tipo         TEXT NOT NULL DEFAULT 'Padrão',
  favorito     BOOLEAN NOT NULL DEFAULT false,
  contagem_uso INTEGER NOT NULL DEFAULT 0,
  fornecedor_id INTEGER REFERENCES public.fornecedores(id),
  itens        JSONB NOT NULL DEFAULT '[]',
  created_by   INTEGER REFERENCES public.usuarios(id),
  created_at   TIMESTAMP NOT NULL DEFAULT now(),
  updated_at   TIMESTAMP NOT NULL DEFAULT now()
);

-- ─── 3. MATERIAIS ─────────────────────────────────────────────

CREATE TABLE public.materiais (
  id                 SERIAL PRIMARY KEY,
  codv2              TEXT,
  nome               TEXT NOT NULL,
  descricao          TEXT,
  categoria          TEXT,
  unidade            TEXT NOT NULL DEFAULT 'UN',
  estoque_atual      NUMERIC(15,4) NOT NULL DEFAULT 0,
  estoque_minimo     NUMERIC(15,4) NOT NULL DEFAULT 0,
  estoque_projetado  NUMERIC(15,4),
  setor_id           INTEGER REFERENCES public.setores(id),
  localizacao_setor  TEXT,
  preco_referencia   NUMERIC(15,4),
  ativo              BOOLEAN NOT NULL DEFAULT true,
  created_at         TIMESTAMP NOT NULL DEFAULT now(),
  updated_at         TIMESTAMP NOT NULL DEFAULT now(),
  CONSTRAINT materiais_codv2_unique UNIQUE (codv2)
);

CREATE TABLE public.material_fornecedores (
  id                SERIAL PRIMARY KEY,
  material_id       INTEGER REFERENCES public.materiais(id),
  fornecedor_id     INTEGER REFERENCES public.fornecedores(id),
  preco_unitario    NUMERIC(15,4),
  prazo_medio_dias  INTEGER,
  unidade           TEXT,
  quantidade_minima NUMERIC(15,4),
  observacoes       TEXT,
  updated_at        TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE public.estoque_por_setor (
  id          SERIAL PRIMARY KEY,
  material_id INTEGER REFERENCES public.materiais(id),
  setor_id    INTEGER REFERENCES public.setores(id),
  quantidade  NUMERIC(15,4) NOT NULL DEFAULT 0,
  localizacao TEXT,
  updated_at  TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE public.movimentacoes (
  id               SERIAL PRIMARY KEY,
  tipo             movimentacao_tipo NOT NULL,
  material_id      INTEGER REFERENCES public.materiais(id),
  codv2            TEXT,
  quantidade       NUMERIC(15,4),
  unidade          TEXT,
  setor_origem_id  INTEGER REFERENCES public.setores(id),
  setor_destino_id INTEGER REFERENCES public.setores(id),
  occ_id           INTEGER,
  justificativa    TEXT,
  usuario_id       INTEGER REFERENCES public.usuarios(id),
  usuario_nome     TEXT,
  created_at       TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE public.alertas_estoque (
  id              SERIAL PRIMARY KEY,
  material_id     INTEGER REFERENCES public.materiais(id),
  codv2           TEXT,
  nivel           TEXT NOT NULL DEFAULT 'warning',
  mensagem        TEXT,
  limiar_estoque  NUMERIC(15,4),
  resolvido       BOOLEAN NOT NULL DEFAULT false,
  resolvido_em    TIMESTAMP,
  created_at      TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE public.consumo_programado (
  id                SERIAL PRIMARY KEY,
  material_id       INTEGER REFERENCES public.materiais(id),
  codv2             TEXT,
  descricao         TEXT,
  quantidade_deduzir NUMERIC(15,4),
  unidade           TEXT,
  setor_id          INTEGER REFERENCES public.setores(id),
  frequencia        frequencia_enum,
  hora_execucao     TEXT NOT NULL DEFAULT '08:00',
  dia_semana        INTEGER,
  dia_mes           INTEGER,
  proxima_execucao  TIMESTAMP,
  ultima_execucao   TIMESTAMP,
  observacoes       TEXT,
  ativo             BOOLEAN NOT NULL DEFAULT true,
  created_at        TIMESTAMP NOT NULL DEFAULT now(),
  updated_at        TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE public.preco_historico (
  id            SERIAL PRIMARY KEY,
  material_id   INTEGER REFERENCES public.materiais(id),
  codv2         TEXT NOT NULL,
  fornecedor_id INTEGER REFERENCES public.fornecedores(id),
  occ_id        INTEGER,
  preco         NUMERIC(15,4) NOT NULL,
  quantidade    NUMERIC(15,4),
  variacao      NUMERIC(10,4),
  created_at    TIMESTAMP NOT NULL DEFAULT now()
);

-- ─── 4. OCCs ──────────────────────────────────────────────────

CREATE TABLE public.occs (
  id               SERIAL PRIMARY KEY,
  numero           TEXT,
  nome             TEXT,
  fornecedor_id    INTEGER REFERENCES public.fornecedores(id),
  status           occ_status NOT NULL DEFAULT 'Rascunho',
  prioridade       prioridade_enum NOT NULL DEFAULT 'Normal',
  data_entrega     TIMESTAMP,
  data_envio       TIMESTAMP,
  data_recebimento TIMESTAMP,
  atrasada         BOOLEAN NOT NULL DEFAULT false,
  observacoes      TEXT,
  total_valor      NUMERIC(15,2) NOT NULL DEFAULT 0,
  template_id      INTEGER REFERENCES public.templates(id),
  created_by       INTEGER REFERENCES public.usuarios(id),
  created_at       TIMESTAMP NOT NULL DEFAULT now(),
  updated_at       TIMESTAMP NOT NULL DEFAULT now(),
  CONSTRAINT occs_numero_unique UNIQUE (numero)
);

CREATE TABLE public.occ_itens (
  id                  SERIAL PRIMARY KEY,
  occ_id              INTEGER NOT NULL REFERENCES public.occs(id) ON DELETE CASCADE,
  material_id         INTEGER REFERENCES public.materiais(id),
  codv2               TEXT,
  nome_material       TEXT,
  quantidade          NUMERIC(15,4),
  quantidade_recebida NUMERIC(15,4),
  preco_unitario      NUMERIC(15,4) NOT NULL DEFAULT 0,
  unidade             TEXT,
  subtotal            NUMERIC(15,2) NOT NULL DEFAULT 0
);

CREATE TABLE public.occ_timeline (
  id              SERIAL PRIMARY KEY,
  occ_id          INTEGER NOT NULL REFERENCES public.occs(id) ON DELETE CASCADE,
  status_anterior TEXT,
  status_novo     TEXT NOT NULL,
  comentario      TEXT,
  usuario_id      INTEGER REFERENCES public.usuarios(id),
  usuario_nome    TEXT NOT NULL DEFAULT 'Sistema',
  created_at      TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE public.occ_pagamentos (
  id               SERIAL PRIMARY KEY,
  occ_id           INTEGER NOT NULL REFERENCES public.occs(id) ON DELETE CASCADE,
  descricao        TEXT,
  valor            NUMERIC(15,2),
  data_vencimento  TIMESTAMP,
  data_pagamento   TIMESTAMP,
  status           TEXT NOT NULL DEFAULT 'Pendente',
  forma_pagamento  TEXT,
  observacoes      TEXT,
  created_at       TIMESTAMP NOT NULL DEFAULT now()
);

-- ─── 5. PORTAL FORNECEDOR ─────────────────────────────────────

CREATE TABLE public.fornecedor_usuarios (
  id            SERIAL PRIMARY KEY,
  fornecedor_id INTEGER REFERENCES public.fornecedores(id),
  nome          TEXT,
  username      TEXT,
  senha_hash    TEXT,
  email         TEXT,
  ativo         BOOLEAN NOT NULL DEFAULT true,
  ultimo_login  TIMESTAMP,
  created_at    TIMESTAMP NOT NULL DEFAULT now(),
  updated_at    TIMESTAMP NOT NULL DEFAULT now(),
  CONSTRAINT fornecedor_usuarios_username_unique UNIQUE (username)
);

CREATE TABLE public.portais (
  id                         SERIAL PRIMARY KEY,
  token                      TEXT NOT NULL,
  occ_id                     INTEGER NOT NULL REFERENCES public.occs(id),
  fornecedor_id              INTEGER NOT NULL REFERENCES public.fornecedores(id),
  status                     TEXT NOT NULL DEFAULT 'Rascunho',
  titulo                     TEXT,
  validade_resposta          TIMESTAMP,
  condicoes_especiais        TEXT,
  mensagem_fornecedor        TEXT,
  requer_aprovacao_diretoria BOOLEAN NOT NULL DEFAULT false,
  notificacao_email_enviada  BOOLEAN NOT NULL DEFAULT false,
  respondido_em              TIMESTAMP,
  respondido_por_nome        TEXT,
  respondido_por_email       TEXT,
  observacoes_fornecedor     TEXT,
  frete_valor                NUMERIC(15,2) DEFAULT 0,
  prazo_entrega_dias         INTEGER,
  condicao_pagamento_fornecedor TEXT,
  acessos                    INTEGER NOT NULL DEFAULT 0,
  aprovado_por               INTEGER REFERENCES public.usuarios(id),
  aprovado_em                TIMESTAMP,
  created_by                 INTEGER REFERENCES public.usuarios(id),
  created_at                 TIMESTAMP NOT NULL DEFAULT now(),
  updated_at                 TIMESTAMP NOT NULL DEFAULT now(),
  CONSTRAINT portais_token_unique UNIQUE (token)
);

CREATE TABLE public.portal_itens_resposta (
  id                     SERIAL PRIMARY KEY,
  portal_id              INTEGER NOT NULL REFERENCES public.portais(id) ON DELETE CASCADE,
  occ_item_id            INTEGER REFERENCES public.occ_itens(id),
  material_id            INTEGER REFERENCES public.materiais(id),
  codv2                  TEXT,
  descricao_item         TEXT,
  quantidade             TEXT,
  unidade                TEXT,
  preco_unitario_proposto TEXT,
  imposto_pct            NUMERIC(5,2) DEFAULT 0,
  subtotal               NUMERIC(15,2) DEFAULT 0,
  disponivel             BOOLEAN NOT NULL DEFAULT true,
  observacoes            TEXT
);

-- ─── 6. ORÇAMENTOS ────────────────────────────────────────────

CREATE TABLE public.orcamentos (
  id                 SERIAL PRIMARY KEY,
  numero             TEXT,
  titulo             TEXT,
  descricao          TEXT,
  fornecedor_id      INTEGER REFERENCES public.fornecedores(id),
  status             TEXT NOT NULL DEFAULT 'Cotado',
  data_cotacao       TIMESTAMP,
  data_validade      TIMESTAMP,
  total_valor        NUMERIC(15,2),
  prazo_entrega_dias INTEGER,
  condicao_pagamento TEXT,
  notas_internas     TEXT,
  pdf_nome           TEXT,
  occ_id             INTEGER REFERENCES public.occs(id),
  created_by         INTEGER REFERENCES public.usuarios(id),
  created_at         TIMESTAMP NOT NULL DEFAULT now(),
  updated_at         TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE public.orcamento_itens (
  id             SERIAL PRIMARY KEY,
  orcamento_id   INTEGER NOT NULL REFERENCES public.orcamentos(id) ON DELETE CASCADE,
  material_id    INTEGER REFERENCES public.materiais(id),
  codv2          TEXT,
  descricao_item TEXT,
  quantidade     NUMERIC(15,4),
  unidade        TEXT,
  preco_unitario NUMERIC(15,4),
  subtotal       NUMERIC(15,2) NOT NULL DEFAULT 0
);

-- ─── 7. PEDIDOS FÁBRICA ───────────────────────────────────────

CREATE TABLE public.pedidos_fabrica (
  id                SERIAL PRIMARY KEY,
  numero            TEXT NOT NULL,
  setor_solicitante TEXT NOT NULL,
  solicitante_id    INTEGER REFERENCES public.usuarios(id),
  solicitante_nome  TEXT NOT NULL,
  status            TEXT NOT NULL DEFAULT 'Pendente',
  prioridade        TEXT NOT NULL DEFAULT 'Normal',
  data_necessaria   TIMESTAMP,
  observacoes       TEXT,
  created_at        TIMESTAMP NOT NULL DEFAULT now(),
  updated_at        TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE public.pedido_fabrica_itens (
  id                SERIAL PRIMARY KEY,
  pedido_fabrica_id INTEGER NOT NULL REFERENCES public.pedidos_fabrica(id) ON DELETE CASCADE,
  material_id       INTEGER REFERENCES public.materiais(id),
  codv2             TEXT,
  descricao_item    TEXT NOT NULL,
  quantidade        NUMERIC(15,4) NOT NULL,
  unidade           TEXT NOT NULL,
  justificativa     TEXT
);

CREATE TABLE public.pedido_fabrica_historico (
  id                SERIAL PRIMARY KEY,
  pedido_fabrica_id INTEGER NOT NULL REFERENCES public.pedidos_fabrica(id) ON DELETE CASCADE,
  status_anterior   TEXT,
  status_novo       TEXT NOT NULL,
  observacoes       TEXT,
  usuario_nome      TEXT,
  created_at        TIMESTAMP NOT NULL DEFAULT now()
);

-- ─── 8. FOREIGN KEY TARDIA (movimentacoes → occs) ────────────

ALTER TABLE public.movimentacoes
  ADD CONSTRAINT movimentacoes_occ_id_fk
  FOREIGN KEY (occ_id) REFERENCES public.occs(id);

ALTER TABLE public.preco_historico
  ADD CONSTRAINT preco_historico_occ_id_fk
  FOREIGN KEY (occ_id) REFERENCES public.occs(id);

-- ─── 9. ÍNDICES ÚTEIS ─────────────────────────────────────────

CREATE INDEX idx_materiais_codv2         ON public.materiais(codv2);
CREATE INDEX idx_materiais_categoria     ON public.materiais(categoria);
CREATE INDEX idx_occs_status             ON public.occs(status);
CREATE INDEX idx_occs_fornecedor         ON public.occs(fornecedor_id);
CREATE INDEX idx_occ_itens_occ_id        ON public.occ_itens(occ_id);
CREATE INDEX idx_movimentacoes_material  ON public.movimentacoes(material_id);
CREATE INDEX idx_movimentacoes_created   ON public.movimentacoes(created_at);
CREATE INDEX idx_preco_historico_mat     ON public.preco_historico(material_id);
CREATE INDEX idx_portais_token           ON public.portais(token);
CREATE INDEX idx_portais_occ_id          ON public.portais(occ_id);
CREATE INDEX idx_alertas_material        ON public.alertas_estoque(material_id);
CREATE INDEX idx_pedidos_status          ON public.pedidos_fabrica(status);

-- =============================================================
-- FIM — 23 tabelas + 5 ENUMs + índices prontos para Supabase
-- =============================================================
