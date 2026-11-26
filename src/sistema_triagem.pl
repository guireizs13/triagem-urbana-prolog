% ==============================================================================
% SISTEMA DE TRIAGEM E PRIORIZACAO DE PROBLEMAS URBANOS
% Disciplina: Logica para Ciencia da Computacao (UNIVASF)
% Linguagem: SWI-Prolog
% ==============================================================================
% Descricao:
%   Sistema que classifica problemas urbanos, identifica a secretaria
%   responsavel e verifica se o atendimento e possivel.
%   Os dados sao ficticios, baseados em situacoes reais.
% ==============================================================================

% ==============================================================================
% 1. BASE DE CONHECIMENTO (FATOS)
% ==============================================================================

% ------------------------------------------------------------------------------
% 1.1 Localidades Urbanas
% Guarda o bairro, o tipo de via e se existe hospital ou escola por perto.
% local_urbano(IdLocal, Bairro, TipoVia, PontoCriticoProximo).
% ------------------------------------------------------------------------------
local_urbano(loc01, centro, via_arterial, hospital).
local_urbano(loc02, centro, via_local, nenhum).
local_urbano(loc03, santo_antonio, via_coletora, escola).
local_urbano(loc04, planalto, via_arterial, nenhum).
local_urbano(loc05, primavera, via_local, nenhum).
local_urbano(loc06, divino, via_coletora, hospital).
local_urbano(loc07, prado, via_local, escola).

% ------------------------------------------------------------------------------
% 1.2 Tipos de Problemas Urbanos
% Define a categoria, a gravidade e o custo estimado de cada problema.
% tipo_problema(Problema, Categoria, SeveridadeBase, CustoEstimado).
% ------------------------------------------------------------------------------
tipo_problema(semaforo_apagado, transito, grave, 800).
tipo_problema(placa_sinalizacao_caida, transito, moderada, 450).

tipo_problema(buraco_grave, pavimentacao, grave, 1500).
tipo_problema(buraco_moderado, pavimentacao, moderada, 900).
tipo_problema(buraco_leve, pavimentacao, leve, 300).

tipo_problema(alagamento_cronico, drenagem, grave, 12000).
tipo_problema(bueiro_entupido, drenagem, moderada, 600).

tipo_problema(curto_rede_eletrica, iluminacao, grave, 2200).
tipo_problema(poste_apagado, iluminacao, moderada, 500).

tipo_problema(vazamento_esgoto, saneamento, grave, 3500).
tipo_problema(acumulo_lixo, limpeza_urbana, leve, 400).
tipo_problema(poda_arvore_risco, meio_ambiente, moderada, 700).

% ------------------------------------------------------------------------------
% 1.3 Secretarias Municipais
% Registra o orcamento disponivel e se a secretaria possui equipe.
% secretaria(IdSecretaria, OrcamentoDisponivel, EquipeDisponivel).
% ------------------------------------------------------------------------------
secretaria(sec_obras, 10000, sim).
secretaria(sec_transito, 5000, sim).
secretaria(sec_servicos_publicos, 4000, nao).
secretaria(sec_saneamento, 2000, nao).
secretaria(sec_meio_ambiente, 1500, sim).

% ------------------------------------------------------------------------------
% 1.4 Responsabilidade das Secretarias
% Indica quais tipos de problemas cada secretaria atende.
% atende_categoria(IdSecretaria, Categoria).
% ------------------------------------------------------------------------------
atende_categoria(sec_obras, pavimentacao).
atende_categoria(sec_obras, drenagem).
atende_categoria(sec_transito, transito).
atende_categoria(sec_servicos_publicos, iluminacao).
atende_categoria(sec_servicos_publicos, limpeza_urbana).
atende_categoria(sec_saneamento, saneamento).
atende_categoria(sec_meio_ambiente, meio_ambiente).

% ------------------------------------------------------------------------------
% 1.5 Chamados da Populacao
% Registra o problema, local, turno afetado e quantidade de relatos.
% chamado(IdChamado, Problema, IdLocal, TurnoAfetado, RelatosPopulares).
% ------------------------------------------------------------------------------

% ch01: Problema grave perto de hospital, com muitos relatos (Emergencia).
chamado(ch01, semaforo_apagado, loc01, diurno_noturno, 25).

% ch02: Problema leve em via local, no mesmo bairro de ch01 (Baixa).
chamado(ch02, buraco_leve, loc02, diurno, 3).

% ch03: Buraco grave perto de escola, com atendimento possivel (Emergencia).
chamado(ch03, buraco_grave, loc03, diurno_noturno, 18).

% ch04: Alagamento grave perto de hospital, mas sem orcamento suficiente.
chamado(ch04, alagamento_cronico, loc06, diurno_noturno, 30).

% ch05: Buraco grave longe de pontos criticos (Alta, atendimento possivel).
chamado(ch05, buraco_grave, loc04, diurno_noturno, 10).

% ch06: Poste apagado a noite, com risco, mas sem equipe disponivel (Alta).
chamado(ch06, poste_apagado, loc05, noturno, 6).

% ch07: Bueiro entupido com muitos relatos (Alta, atendimento possivel).
chamado(ch07, bueiro_entupido, loc04, diurno, 22).

% ch08: Esgoto perto de escola, sem equipe e sem orcamento suficiente.
chamado(ch08, vazamento_esgoto, loc07, diurno_noturno, 12).

% ch09: Problema moderado, sem risco elevado ou muitos relatos (Media).
chamado(ch09, placa_sinalizacao_caida, loc05, diurno, 4).

% ch10: Poste apagado relatado apenas durante o dia (Media).
chamado(ch10, poste_apagado, loc02, diurno, 2).

% ch11: Problema leve, mas sem equipe disponivel (Baixa).
chamado(ch11, acumulo_lixo, loc05, diurno, 5).

% ch12: Semaforo apagado em via arterial durante o dia (Alta).
chamado(ch12, semaforo_apagado, loc04, diurno, 8).