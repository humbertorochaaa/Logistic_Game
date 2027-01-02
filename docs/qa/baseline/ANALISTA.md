# Parecer independente — 0.6.2-teste.5
SHA `21fbdb4dae27e433f66b8decaaa0a05d0b750ad5`; leitura estática README, docs/Carreira_062.md, docs/Testes_062.md, desenvolvimento e src/{diretoria,tutorial62,mercado,armazenagem,progresso62,risco62,carreira,partida,jogo}. Nenhuma sessão gráfica própria; QA em relatório separado.
## Ciclo e experiência
A carreira de armazenagem manual→expansão→transporte possui progressão coerente. Reserva física por palete, fila e segunda doca, endereços, tutorial derivado do estado, 1/5/10× e F6, seguro dinâmico, extrato, margem de contratos, progressão 50 níveis e nove municípios já existem. Não são propostas novas. Documentação informa limites da rendição 24h, aluguel automático sem devolução, B2C com dois destinos, retorno físico após perdas ausente e malha inicial comum 8×6. Hipóteses de UX/economia exigem playtest, não são bugs demonstrados.
## Backlog consultivo
| ID / prioridade | Problema e proposta | Benefício / dependências / risco | Esforço / impacto | Aceite e testes QA | Etapa |
|---|---|---|---|---|---|
| GD-01 P0 | Validar 50 níveis/endurance em 1/3/6 filiais; auditoria de volumes, caixa e contadores | Estabilidade; depende seeds/runner; risco duração | Médio/Alto | Repetição determinística, integridade e métricas | próxima |
| GD-02 P1 | Previsão da ocupação e agenda de docas (fila/vagas já existem) | Decisão antes do aceite; depende estados de contrato; risco estimativa ilusória | Médio/Alto | Duas cargas encaixam, terceira revela conflito; sem mutar estado | próxima |
| GD-03 P1 | Devolver veículo alugado desocupado | Controlar custos recorrentes; depende locação/contrato; risco cobrança dupla | Médio/Alto | Bloqueia em uso, termina renovação; save e conciliação única | próxima |
| GD-04 P1 | Projetar caixa futuro 30 dias (margem e recebíveis já existem) | Planejar capital de giro, custos fixos e cenário pessimista; risco falsa precisão | Médio/Alto | Conferir extrato determinístico, sem promessa | seguinte |
| GD-05 P2 | Retorno físico e continuidade parcial B2C após sinistro | Recuperar encomendas restantes; depende máquina de estados/regras; risco duplicidade | Alto/Alto | Rastrear remanescentes, recibos e seguro único | médio prazo |
| GD-06 P2 | Rendição efetiva entre turnos | Operação contínua; depende regra de pessoal; risco perder tarefa | Médio/Médio | Virada com/sem substituto, reserva conservada | médio prazo |
| GD-07 P2 | Plantas por família de imóvel | Escolhas espaciais reais; depende arte, planta e migração; risco quebrar saves | Alto/Médio | Preservar 8×6 legado, corredores e capacidade | médio prazo |
| GD-08 P3 | Ordenação manual de paradas (já há proximidade automática) | Estratégia de rota; depende retorno e atlas; risco prazo inviável | Médio/Médio | Comparar distância/prazo e recibos sem teleporte | futuro |
Priorizar GD-01, GD-02, GD-03: aumentar confiabilidade antes de crescimento de escopo. As propostas são consultivas, não implementadas.
