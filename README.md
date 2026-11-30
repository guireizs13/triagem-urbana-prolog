# Roteiro de Consultas e Validação — SWI-Prolog

Este documento reúne oito cenários de teste para o programa [`src/sistema_triagem.pl`](../src/sistema_triagem.pl), demonstrando consultas específicas, consultas abertas com *backtracking*, diferenciação de localidades e turnos, negação por falha e geração de listas ordenadas.

> **Nota:** Os resultados abaixo são os **esperados** para a base de 12 chamados e as regras descritas no projeto. Confirme-os no seu ambiente antes de declará-los como resultados efetivamente obtidos. A apresentação textual pode variar ligeiramente conforme a versão do SWI-Prolog e o uso de `;` para solicitar outras soluções.

## Como reproduzir

Abra o terminal na raiz do repositório e execute:

```powershell
swipl src/sistema_triagem.pl
```

Quando aparecer o prompt `?-`, digite as consultas apresentadas abaixo. O `?-` faz parte da representação do diálogo com o Prolog e não precisa ser digitado novamente. Use `;` para solicitar outra solução. Para sair, execute `halt.`.

---

## Consulta 1 — Direcionamento para a secretaria responsável

**Objetivo:** Verificar a inferência relacional que cruza `chamado/5`, `tipo_problema/4` e `atende_categoria/2`.

```prolog
?- secretaria_responsavel(ch01, Secretaria).
```

**Resultado esperado:**

```prolog
Secretaria = sec_transito.
```

---

## Consulta 2 — Exclusão mútua na classificação de prioridade

**Objetivo:** Confirmar que um chamado que satisfaz múltiplos critérios (`ch01`: problema grave em hospital, risco à segurança e 25 relatos) recebe apenas a prioridade `emergencia`, sem também receber `alta`.

```prolog
?- prioridade_chamado(ch01, Prioridade).
```

**Resultado esperado:**

```prolog
Prioridade = emergencia ;
false.
```

O `false` final pode aparecer ao solicitar outra solução com `;`; não significa que a classificação inicial falhou.

---

## Consulta 3 — Granularidade de localidades no mesmo bairro

**Objetivo:** Comparar ocorrências no bairro `centro`: `ch01` em `loc01` (próxima a hospital) e `ch02` e `ch10` em `loc02` (via local comum). O bairro, sozinho, não determina a prioridade.

```prolog
?- chamado(C, Prob, Loc, _, _), local_urbano(Loc, centro, Via, Ponto), prioridade_chamado(C, Prio).
```

**Resultado esperado:**

```prolog
C = ch01,
Prob = semaforo_apagado,
Loc = loc01,
Via = via_arterial,
Ponto = hospital,
Prio = emergencia ;

C = ch02,
Prob = buraco_leve,
Loc = loc02,
Via = via_local,
Ponto = nenhum,
Prio = baixa ;

C = ch10,
Prob = poste_apagado,
Loc = loc02,
Via = via_local,
Ponto = nenhum,
Prio = media.
```

---

## Consulta 4 — Diferenciação de turno: iluminação e semáforo

**Objetivo:** Demonstrar que `poste_apagado` gera risco quando afeta a noite (`ch06`), mas não apenas durante o dia (`ch10`); `semaforo_apagado` gera risco mesmo no período diurno (`ch12`).

```prolog
?- risco_seguranca_publica(ch06).
```

**Resultado esperado:**

```prolog
true.
```

```prolog
?- risco_seguranca_publica(ch10).
```

**Resultado esperado:**

```prolog
false.
```

```prolog
?- risco_seguranca_publica(ch12).
```

**Resultado esperado:**

```prolog
true.
```

---

## Consulta 5 — Classificação geral dos chamados com variáveis abertas

**Objetivo:** Demonstrar *backtracking* e classificação exclusiva dos 12 chamados, utilizando a negação por falha (`\+`) após a instanciação do identificador.

```prolog
?- prioridade_chamado(Chamado, Prioridade).
```

**Resultado esperado (pressionando `;` entre as respostas):**

```prolog
Chamado = ch01, Prioridade = emergencia ;
Chamado = ch03, Prioridade = emergencia ;
Chamado = ch04, Prioridade = emergencia ;
Chamado = ch08, Prioridade = emergencia ;
Chamado = ch05, Prioridade = alta ;
Chamado = ch06, Prioridade = alta ;
Chamado = ch07, Prioridade = alta ;
Chamado = ch12, Prioridade = alta ;
Chamado = ch09, Prioridade = media ;
Chamado = ch10, Prioridade = media ;
Chamado = ch02, Prioridade = baixa ;
Chamado = ch11, Prioridade = baixa.
```

**Verificação adicional da quantidade de soluções:**

```prolog
?- findall(C-P, prioridade_chamado(C, P), Lista), length(Lista, Total).
```

**Esperado:** `Total = 12`, sem chamados duplicados na lista.

---

## Consulta 6 — Diagnóstico de bloqueio simples e duplo

**Objetivo:** Identificar impedimentos operacionais: `ch04` excede o orçamento disponível de `sec_obras` (R$ 12.000 contra R$ 10.000); `ch08` não dispõe de equipe e excede o orçamento de `sec_saneamento` (R$ 3.500 contra R$ 2.000).

```prolog
?- chamado_bloqueado(ch04, Motivo).
```

**Resultado esperado:**

```prolog
Motivo = orcamento_insuficiente.
```

```prolog
?- chamado_bloqueado(ch08, Motivo).
```

**Resultado esperado:**

```prolog
Motivo = sem_equipe ;
Motivo = orcamento_insuficiente.
```

---

## Consulta 7 — Seleção de ordens de serviço imediatas

**Objetivo:** Integrar prioridade, secretaria competente e viabilidade operacional. Selecionar apenas chamados de prioridade `emergencia` ou `alta` que possam ser atendidos, excluindo `ch04`, `ch06` e `ch08`.

```prolog
?- ordem_servico_imediata(Chamado, Secretaria, Prioridade).
```

**Resultado esperado:**

```prolog
Chamado = ch01, Secretaria = sec_transito, Prioridade = emergencia ;
Chamado = ch03, Secretaria = sec_obras, Prioridade = emergencia ;
Chamado = ch05, Secretaria = sec_obras, Prioridade = alta ;
Chamado = ch07, Secretaria = sec_obras, Prioridade = alta ;
Chamado = ch12, Secretaria = sec_transito, Prioridade = alta.
```

---

## Consulta 8 — Geração da fila de despacho ordenada

**Objetivo:** Construir uma lista via `findall/3` e `append/3` com todas as ocorrências de `emergencia` antes das de prioridade `alta`.

```prolog
?- fila_despacho_ordenada(Fila).
```

**Resultado esperado:**

```prolog
Fila = [
    despacho(ch01, sec_transito, emergencia),
    despacho(ch03, sec_obras, emergencia),
    despacho(ch05, sec_obras, alta),
    despacho(ch07, sec_obras, alta),
    despacho(ch12, sec_transito, alta)
].
```

**Observação:** A regra ordena por **nível de prioridade** (`emergencia` antes de `alta`); não ordena por horário de cadastro ou por quantidade de relatos dentro de cada nível.
