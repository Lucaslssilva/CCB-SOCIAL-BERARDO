-- ============================================================================
-- CCB SOCIAL BERARDO — SCHEMA SUPABASE (PostgreSQL)
-- Inclui todas as tabelas do Figma + Ficha de Cadastro Socioeconômico (SCFV),
-- NIS, CPF, RG, Foto de Perfil, Anexos, Composição Familiar e Contagem de Cestas.
-- ============================================================================

create extension if not exists "pgcrypto";

-- ----------------------------------------------------------------------------
-- 1. TABELA DE PERFIS DE USUÁRIOS (Assistentes Sociais / Equipe CCB Social)
-- ----------------------------------------------------------------------------
create table if not exists public.perfis (
  id uuid primary key references auth.users(id) on delete cascade,
  nome_completo text not null,
  email text not null,
  telefone text,
  cargo text not null default 'Assistente Social',
  unidade text not null default 'CCB Social Berardo',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.perfis (id, nome_completo, email, telefone)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'nome_completo', 'Assistente Social'),
    coalesce(new.email, ''),
    coalesce(new.raw_user_meta_data->>'telefone', '')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- ----------------------------------------------------------------------------
-- 2. TABELA DE CURSOS PROFISSIONALIZANTES CCB
-- (Telas: Cursos, Curso — Sobre, Adicionar curso, Editar curso)
-- ----------------------------------------------------------------------------
create table if not exists public.cursos (
  id uuid primary key default gen_random_uuid(),
  nome text not null unique,
  nome_curto text not null,
  professor text not null,
  sobre text not null default 'Aprenda técnicas práticas e conhecimentos fundamentais para iniciar sua atuação profissional.',
  dias_aulas text not null default 'Terças e quintas-feiras',
  horario text not null default '14h às 16h',
  carga_horaria text not null default '40 horas',
  total_vagas integer not null default 20,
  data_inicio text not null default '10/08/2026',
  local_aulas text not null default 'CCB Social Berardo',
  icone text not null default 'magic',
  alunos_matriculados integer not null default 0,
  ativo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 3. TABELA DE JOVENS — FICHA DE CADASTRO SOCIOECONÔMICO (SCFV / CadÚnico Social)
-- Contém todos os campos do Figma + Ficha SCFV (NIS, RG, CPF, Foto, Anexos,
-- Saúde, Escolaridade, Composição Familiar, Moradia e Contagem de Cestas)
-- ----------------------------------------------------------------------------
create table if not exists public.jovens (
  id uuid primary key default gen_random_uuid(),
  -- Dados do Beneficiário(a)
  nome_completo text not null,
  data_nascimento text not null,
  idade integer not null default 17,
  genero text not null default 'Feminino',
  etnia text not null default 'Parda', -- Cor/Etnia
  cpf_beneficiario text not null default '',
  endereco text not null default '',
  cep text not null default '',
  bairro text not null default 'Berardo',
  -- Escolaridade & Vestuário
  escola text not null default '',
  serie text not null default '',
  horario_escolar text not null default '',
  turno_escolar text not null default 'Manhã',
  tamanho_camisa text not null default 'M',
  -- Filiação, Responsável & Documentos (NIS / RG / CPF)
  filiacao text not null default '',
  responsavel_familiar text not null,
  grau_parentesco text not null default 'Mãe',
  telefone text not null default '',
  telefone_secundario text not null default '',
  nis text not null default '',
  rg_responsavel text not null default '',
  cpf_responsavel text not null default '',
  -- Sobre o Beneficiário & Saúde (SCFV)
  fez_curso_anterior boolean not null default false,
  qual_curso_anterior text not null default '',
  onde_curso_anterior text not null default '',
  problema_saude boolean not null default false,
  qual_problema_saude text not null default '',
  possui_deficiencia boolean not null default false,
  qual_deficiencia text not null default '',
  uso_medicacao_controlada boolean not null default false,
  qual_medicacao text not null default '',
  acompanhamento_medico boolean not null default false,
  qual_acompanhamento text not null default '',
  -- Composição Familiar & Moradia
  pessoas_na_casa integer not null default 4,
  qtd_adultos integer not null default 2,
  qtd_criancas integer not null default 1,
  qtd_adolescentes integer not null default 1,
  qtd_idosos integer not null default 0,
  tipo_moradia text not null default 'Casa Alugada', -- Casa Própria, Casa Alugada, Casa Cedida
  renda_familiar numeric(10, 2) not null default 0,
  beneficiario_programa_social boolean not null default true,
  qual_programa_social text not null default 'Bolsa Família',
  valor_programa_social numeric(10, 2) not null default 600.00,
  composicao_familiar_json jsonb not null default '[]'::jsonb,
  observacoes text not null default '',
  autoriza_uso_imagem boolean not null default true,
  -- Foto de Perfil & Anexos de Documentos
  avatar_asset text not null default 'assets/images/avatar_ana.png',
  foto_perfil_path text,
  anexos jsonb not null default '["RG_CPF_Responsavel.pdf", "Folha_Resumo_CadUnico_NIS.pdf", "Comprovante_Residencia.jpg"]'::jsonb,
  -- Cursos & Benefícios (Cestas Básicas + Contagem)
  curso_id uuid references public.cursos(id) on delete set null,
  curso_nome text not null default 'Curso de Trança Afro',
  incluir_fila_cesta boolean not null default true,
  status_cesta text not null default 'Aguardando',
  cestas_recebidas integer not null default 1,
  status_ativo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 4. TABELA DE FILA E CONTAGEM DE CESTAS BÁSICAS
-- ----------------------------------------------------------------------------
create table if not exists public.cestas_basicas (
  id uuid primary key default gen_random_uuid(),
  jovem_id uuid references public.jovens(id) on delete cascade,
  responsavel_nome text not null,
  jovem_nome text not null,
  nis text not null default '',
  pessoas_na_casa integer not null default 4,
  status text not null default 'Aguardando' check (status in ('Entregue', 'Aguardando')),
  total_entregues integer not null default 1,
  data_ultima_entrega text not null default '10/11/2026',
  proxima_entrega text not null default '10/12/2026',
  local_retirada text not null default 'CCB Social Berardo',
  observacoes text not null default 'Cesta básica padrão + kit higiene familiar.',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 5. ROW LEVEL SECURITY (RLS)
-- ----------------------------------------------------------------------------
alter table public.perfis enable row level security;
alter table public.cursos enable row level security;
alter table public.jovens enable row level security;
alter table public.cestas_basicas enable row level security;

drop policy if exists "Acesso total perfis" on public.perfis;
create policy "Acesso total perfis" on public.perfis for all using (true) with check (true);

drop policy if exists "Acesso total cursos" on public.cursos;
create policy "Acesso total cursos" on public.cursos for all using (true) with check (true);

drop policy if exists "Acesso total jovens" on public.jovens;
create policy "Acesso total jovens" on public.jovens for all using (true) with check (true);

drop policy if exists "Acesso total cestas_basicas" on public.cestas_basicas;
create policy "Acesso total cestas_basicas" on public.cestas_basicas for all using (true) with check (true);

-- ----------------------------------------------------------------------------
-- 6. SEED DATA (Dados iniciais completos do Figma + Ficha SCFV + NIS + Contagem)
-- ----------------------------------------------------------------------------
insert into public.cursos (
  id, nome, nome_curto, professor, sobre, dias_aulas, horario,
  carga_horaria, total_vagas, data_inicio, local_aulas, icone, alunos_matriculados
)
values
  (
    '11111111-1111-1111-1111-111111111101',
    'Curso de Trança Afro', 'Trança afro', 'Prof. Carla Nunes',
    'Aprenda técnicas de tranças afro, cuidados com o cabelo e práticas para iniciar sua atuação profissional.',
    'Terças e quintas-feiras', '14h às 16h', '40 horas', 20, '10/08/2026', 'CCB Social Berardo', 'magic', 18
  ),
  (
    '11111111-1111-1111-1111-111111111102',
    'Robótica & Tecnologia', 'Robótica', 'Prof. Diogo Melo',
    'Introdução à lógica de programação, montagem de protótipos eletrônicos, sensores e cultura maker para jovens.',
    'Segundas e quartas-feiras', '09h às 11h', '60 horas', 25, '12/08/2026', 'CCB Social Berardo', 'robot', 24
  ),
  (
    '11111111-1111-1111-1111-111111111103',
    'Inglês', 'Inglês', 'Prof. Sarah Smith',
    'Inglês comunicativo voltado para conversação no dia a dia, atendimento ao público e oportunidades no mercado de trabalho.',
    'Terças e quintas-feiras', '16h às 18h', '60 horas', 35, '15/08/2026', 'CCB Social Berardo', 'language', 30
  ),
  (
    '11111111-1111-1111-1111-111111111104',
    'Mercado & Vendas', 'Mercado', 'Prof. Marcos Lima',
    'Técnicas de atendimento ao cliente, empreendedorismo comunitário, vendas digitais e educação financeira.',
    'Quartas e sextas-feiras', '14h às 16h', '40 horas', 20, '18/08/2026', 'CCB Social Berardo', 'store', 15
  ),
  (
    '11111111-1111-1111-1111-111111111105',
    'Barbearia Profissional', 'Barbearia', 'Prof. Roberto Barber',
    'Formação prática em cortes masculinos, degradê, design de barba, biossegurança e gestão de barbearia.',
    'Sábados', '08h às 12h', '48 horas', 15, '22/08/2026', 'CCB Social Berardo', 'cut', 12
  )
on conflict (nome) do nothing;
