# Como ler o dinheiro na Build 5

O aceite debita os custos diretos uma vez. O quadro da rota separa combustível, demais custos, estimativa tributária e margem. Em contratos com várias viagens, valores intermediários são rateios para acompanhamento. A conclusão do ciclo reconhece a receita, calcula o bônus e atribui XP. O vencimento posterior liquida o título e aumenta o saldo. Reabrir os relatórios não gera lançamentos.

A visão geral separa faturamento, dinheiro recebido e contas abertas. O resultado líquido estimado combina os meses fechados, a operação do mês corrente, a folha acumulada, o FGTS estimado e a provisão fiscal. O fechamento mantém os regimes da edição anterior. Operação predial e manutenção de equipamentos aparecem separadas sem alterar o total original.

Em Resultados, alterne dia, semana ou mês. As semanas são blocos de sete dias de jogo contados da fundação. As barras mostram faturamento, saídas efetivas e saldo final dos oito períodos mais recentes. Cada cor tem escala própria. A tabela compara margens diretas de contratos encerrados, sem rateio de custos fixos. O lucro consolidado está na visão geral e nos fechamentos.

O extrato guarda data e hora do jogo, descrição, categoria, valor e saldo. Quando disponíveis, apresenta unidade, placa, contrato e número fiscal. Custos gerais aparecem como Empresa. Um traço indica que não há referência aplicável ou que o registro é anterior ao detalhamento.

---

# Gestão de contratos • 0.4.0

Os 15 contratantes de `data/carreira.json` alternam modalidades conforme a frequência de compra, confiança, reputação, período e eventos de demanda. As propostas duram quatro dias. Na licitação exclusiva, a preferência por confiança influencia o resultado contra o lance rival. Transportadoras concorrentes absorvem oportunidades expiradas e usam parte do resultado para ampliar a frota e abrir bases simuladas.

## Fluxo financeiro

O aceite reserva a unidade e cobra combustível estimado, adicional da equipe, armazenagem e despacho. São despesas variáveis. O pagamento mensal cobre salários, encargos, aluguel, custos do imóvel, energia, manutenção, serviços e seguros. A locação exige uma caução inicial. Financiamento requer entrada de 30%, com 12% de acréscimo no saldo em dez parcelas.

O demonstrativo estima a margem direta. Custos fixos permanecem no resultado mensal. A provisão de tributos considera a diferença calculada no mês com a receita daquele serviço. A cobrança ocorre no fechamento. Vendas a prazo geram um título e a liquidação posterior afeta o caixa uma vez. Entregar antes de 78% do prazo pode render um bônus de 6%. A multa por insucesso ou rescisão é de 12%. Avaria ou extravio pode ocorrer em operações avançadas sem segurança.

## Experiência empresarial

| Nível | XP total | Mercado |
| --- | ---: | --- |
| Transportadora iniciante | 0 | Contratos locais |
| Operadora local | 500 | Comércio, recorrência e ligação entre municípios |
| Transportadora regional | 2.000 | Paletes e transferências |
| Operadora industrial | 6.000 | Cargas industriais locais |
| Potência logística | 15.000 | Porto, exclusividade e licitação |

As oito faixas iniciais vão de 25–75 XP em pequenos contratos a 1.000–2.000 XP nos estratégicos. Categoria, volume, distância, viagens e requisitos influenciam o valor. A entrega excelente pode somar 8% de XP até o teto da faixa. A integridade, o prazo e a regularidade documental condicionam o sucesso. Não há XP individual por volume ou por viagem.

A confiança de cada cliente varia de 0 a 100. Os patamares começam em 0, 20, 40, 60, 80 e 95. A renovação exige 20, uma indicação pode surgir aos 40 e a exclusividade exige 60. A fidelização aparece no painel a partir de 80. O atendimento soma 9 ou 13 pontos e a falha reduz até 15. A reputação varia separadamente em +2 ou −6. Não há concessão automática de contratos pelo nível.

---

## Referência das edições anteriores e do turno clássico

# Economia e progressão

## De onde vem o dinheiro

Cada unidade expedida tem preço-base, ajuste de demanda, destino e adicional por urgência ou expedição dentro da meta. O valor é fixado ao entrar no veículo. Concluir a entrega reconhece a receita. Um contrato imediato também movimenta o caixa. Um contrato a prazo registra um título. Liquidá-lo só altera o caixa e o saldo a receber. Perdas e tentativas malsucedidas não criam receita de frete.

O catálogo comercial contempla nove tipos de serviço. As escolhas valem para novas entradas. As encomendas já recebidas preservam o contrato de origem. A concorrência se alterna por dia, reduzindo a margem de preço no mercado simulado. A reputação melhora a demanda e libera o contrato industrial a partir de 60 pontos. Os nomes dos prestadores e os valores são escolhas de jogo.

## Imóveis e máquinas

O aluguel custa R$ 5 por metro quadrado por mês no jogo, com uma caução reembolsável para novos contratos. A compra custa R$ 285 por metro quadrado. A unidade inicial permanece ativa. Outros CDs podem ser comprados, alugados ou devolvidos quando estiverem vazios. Mercado imobiliário e preços reais não são simulados.

A área edificada limita a instalação de equipamentos. As docas ocupam a frente do imóvel e têm limite por unidade. O acesso de VUC admite doca compacta. Porta-paletes elevam a capacidade. Esteiras, equipamentos e espaços administrativos alteram a produtividade. A segurança reduz risco. A manutenção recupera a condição. A avaliação usa valorização diária do imóvel e depreciação dos equipamentos por idade e condição. Uma parte do investimento gera despesas recorrentes. Os equipamentos iniciais do Macuco ficam fixos. O jogador posiciona as novas instalações em vagas disponíveis. A área útil para itens adicionais corresponde a 23% da área inicial no Macuco e a 48% nas filiais, com mais 20 m² por ampliação.

A transferência entre CDs usa um frete de apoio contratado. Somente os IDs efetivamente movidos saem da reserva. O outro CD cobra pelo serviço de armazenagem ao longo do tempo e gera contas a receber em cinco dias. O custo de transferência é separado da armazenagem. Cada filial tem seu próprio interior, estoque e receita. Instale pelo menos um porta-paletes antes de receber um lote. O processamento da armazenagem é agregado e progride mesmo quando a filial está fora da tela. Doca, porta-paletes, esteira, empilhadeira, escritório e computador acrescentam 8% cada ao ritmo local. Segurança e sistema fiscal acrescentam 4% cada nas filiais. Os equipamentos de apoio instalados fora do Macuco representam essa capacidade e a posição escolhida. A expedição animada e a frota continuam no Macuco.

## Frota e equipe

A frota tem sete categorias. Compra à vista ou entrada de 25% mais dez parcelas do principal. O financiamento é promocional, sem cálculo bancário de juros. O jogo bloqueia a venda de veículo ativo ou financiado. As grandezas de carga são medidas em metros e quilogramas. Cada posição equivale a uma célula de consolidação, com ocupação conservadora. Na doca só opera um veículo por vez.

Os salários são mensais. Jornadas de seis ou oito horas afetam a fadiga. Treinamento e experiência elevam o nível. Um contador ou o sistema fiscal reduz o tempo de liberação. O motor aumenta o ritmo em 25%. O reforço temporário dá mais 25% e custa R$ 2 por segundo de simulação. A contratação adicional aumenta a folha. A equipe fixa da cena representa as funções da operação. Novas pessoas não ganham avatares exclusivos.

## Trânsito e risco

A velocidade de deslocamento no mapa é acelerada. O jogo considera horário, chuva, obra, interdição, acidente e semáforo. A condução rápida pode causar infrações com custo lúdico de R$ 130. Esse valor não representa uma multa legal. O modelo usa quilômetros de rota e consumo do veículo para calcular combustível a R$ 6,10 por litro simulado. A cobertura extra atenua a despesa em um sinistro.

O sorteio por viagem utiliza semente persistente. Pode haver perda ou roubo da carga, avaria, acidente, roubo do veículo, afastamento e óbito com custo familiar e jurídico. A severidade muda a conservação, o custo do seguro, a disponibilidade do funcionário ou a reputação. Nenhum bairro possui multiplicador de criminalidade. O usuário pode recusar a viagem na doca. Volumes devolvidos permanecem registrados e não são revendidos automaticamente.

## Fechamento

Um dia tem 120 segundos de simulação. À meia-noite o sistema atualiza parcelas e títulos. O mês começa com o saldo final anterior. O saldo final concilia abertura, entradas e saídas efetivas. O demonstrativo usa valores inteiros. Despesas de capital afetam patrimônio e caixa, fora da despesa operacional. O lucro bruto desconta os custos diretos modelados. O resultado de uma viagem não distribui a folha e o aluguel. A aba de fechamento inclui essas despesas e os tributos. O extrato mostra os últimos 400 eventos, o painel de viagem guarda 30 relatórios e a consulta individual mantém as 180 entregas concluídas mais recentes.
