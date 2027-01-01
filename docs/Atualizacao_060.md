# Logistics Empire 0.6.0 • Expedição e rede regional

Prévia para Windows x64 • Godot 4.8 • branch teste

## Como jogar

Abra **Automação e obras** no galpão ou em **G → Operação**. A configuração vale para a unidade selecionada. No modo **Por equipe**, instale um computador e contrate um assistente fiscal e um analista financeiro. Eles podem dividir o mesmo PC, um de cada vez. Com várias docas, mais estações reduzem as filas. A hora do jogo aparece no cabeçalho.

| Equipe | O que fica com o jogador |
| --- | --- |
| Sem os dois especialistas | Selecione **Manual**, solicite os documentos e autorize a saída. |
| Só fiscal | Autorize a saída após o manifesto. |
| Só financeiro | Solicite a documentação. O analista assume a validação comercial. |
| Fiscal e financeiro | Acompanhe a rota em **M**. A equipe despacha após conferir a carga. |

O sistema fiscal avançado é opcional e melhora a produtividade. A documentação existe apenas no jogo. Desative temporariamente as saídas, escolha uma janela de horário ou marque um contrato como prioritário. O prazo continua correndo. Para restringir o turno administrativo, abra **Equipe → Tarefas da equipe**, escolha uma pessoa e altere **Turno**. O padrão flexível mantém o ritmo da carreira anterior.

![Controle de expedições](previas60/automacao.png)

## Obras e ativos

A compra de um PC de R$ 600 inclui mesa, monitor, teclado, mouse e cadeira. Nas partidas antigas, o valor das mesas continua no patrimônio da unidade. A migração remove o objeto separado e sua manutenção, sem crédito em dinheiro nem geração de PCs extras. Os originais 054 continuam separados dos arquivos 060.

| Obra em imóvel próprio | Custo | Tempo simulado | Requisito |
| --- | ---: | ---: | --- |
| Mezanino com escada | R$ 4.800 | 30 s | Apenas térreo existente |
| Andar completo com acesso | R$ 12.500 | 85 s | 300 m² para o primeiro, 500 m² para o segundo |
| Completar mezanino | R$ 7.700 | 55 s | 300 m² e mezanino |
| Elevador | R$ 8.600 | 50 s | Pavimento superior |

Use o seletor superior esquerdo e abra **L**. Os pisos têm ocupação independente. A equipe administrativa percorre cada piso em 4,2 s pela escada ou 1,6 s pelo elevador. A escada ocupa uma faixa lateral. A obra e as filas continuam com outra unidade na tela. No mezanino, a primeira metade do piso está disponível para instalação.

![Pavimento administrativo](previas60/escritorio.png)

Em **Atendimento**, escolha a unidade que dispõe de especialistas. A equipe da central compartilha funcionários e PCs entre as filiais. Use o frete de apoio para levar um veículo ou equipamento elegível do térreo a outra base disponível. A transferência custa R$ 45 mais R$ 3 por quilômetro, arredondados para cima. A equipe é transferida pela ficha da pessoa. Mercadorias circulam pelos contratos de transferência. O destinatário dos contratos de transferência continua sendo a primeira filial compatível.

## Região

Em **M → Toda a região**, consulte os nove municípios. O seletor ao lado percorre os municípios e **Ver município** abre o imóvel correspondente. Os locais adicionais aparecem também em **Imóveis → Litoral e Cubatão**. Há sete novas bases fictícias. Cubatão recebe clientes industriais do universo original. Os clientes adicionais representam construção, comércio, distribuição, serviços portuários e turismo. Os perfis comerciais e preços são decisões de jogo.

![Mapa regional](previas60/regiao.png)

![Base de Cubatão](previas60/cubatao.png)

Os contornos usam os anéis exteriores de uma [base histórica derivada do IBGE](Licenca_IBGE_Pedone.md). O arquivo data/regiao.json referencia o [levantamento da AGEM](https://agem.sp.gov.br/wp-content/uploads/sites/4/2023/01/SINALTUR-Relatorio-Final-RMBS.pdf), o [plano de Bertioga](https://www.bertioga.sp.gov.br/wp/wp-content/uploads/2023/03/PLANO-MUNICIPAL-DE-SANEAMENTO.pdf), o [diagnóstico de Mongaguá](https://mongagua.sp.gov.br/wp-content/uploads/2017/09/03.-Diagnostico-1.pdf) e as [travessias estaduais](https://semil.sp.gov.br/carta-de-servicos-do-orgao/). O grafo representa a sequência de acessos em escala de simulação. Suas linhas, distâncias, tarifas e regras de peso são aproximadas. Não use para navegação.

## Alterações técnicas e correções

- A fila fiscal rodava apenas com o comando global. Agora turno53.gd reserva uma estação e um responsável, verifica disponibilidade e registra o parecer por viagem. O fiscal prepara a carga e valida o manifesto após o embarque. A coleta viaja vazia até o cliente por definição.
- ordem.gd verifica documentação, tributos, jornada da equipe administrativa, restrições de saída, motorista, combustível, condição mecânica, baia, manifesto, custódia e limites. A partida é revalidada ao fechar o veículo. A conciliação exige os recibos e o retorno antes de conceder XP.
- caixa.gd desconta adiantamentos na liquidação e registra estornos. As cobranças futuras usam os prazos do contrato. A rotina contábil existente mantém os vencimentos, tributos, pagamentos e relatórios. O analista valida a expedição e registra custos e provisão. Decisões de investimento continuam manuais.
- estrutura.gd armazena obras e deslocamentos persistentes. planta.gd verifica colisões por piso. O mapa limita o cache de rotas a 256 consultas, preserva os setores urbanos e omite ícones locais no zoom regional.
- carroceria53.gd calcula os pontos de luz de cada modelo na geometria local. A lateral visível recebe os repetidores, evitando desenhar lanternas traseiras na face dianteira. A moto usa a mesma projeção dinâmica na carreira.

![VUC em manobra](previas60/manobra.png)

## Validação no Windows

O teste rede60 cobre os quatro arranjos de equipe, pagamento antecipado, D+30, migração de mobiliário, suspensão, pendências, XP único, salvamento na fila financeira, troca de pisos, central de Santos atendendo Cubatão, transferências, acesso aos municípios e posição das sete novas bases. O teste de migração criou uma partida real na 0.5.4 com dois volumes a bordo, retomou na 0.6.0, conferiu uma liquidação e comparou o hash do original.

As rotinas de regressão exercitaram as 12 modalidades, 13 configurações de frota, três cargas simultâneas, 415 restaurações no teste de concorrência, 46.930 amostras do pátio, passagem da lancha e do rebocador pela ponte, telas de 960 × 540 a 3840 × 2160 e as 19 etapas do guia. As imagens desta página vieram do jogo em execução. O portátil local completou o roteiro gráfico com 22 capturas. A verificação de publicação exige nova execução dos pacotes exportados no Windows, incluindo extração dupla e comparação de hashes do instalador.

## Limites desta etapa

- Faltam a catalogação rua por rua, o relevo altimétrico, as zonas ambientais completas, travessias adicionais e as restrições reais por horário. A representação da serra é parcial. Apenas a balsa Santos–Guarujá integra as rotas. O trânsito de pico e a restrição de pesados na balsa são regras simplificadas.
- Os imóveis regionais reutilizam fundos existentes. Há até dois pisos acima do térreo. RH, atendimento e planejamento ainda não têm filas próprias. Os turnos fixos são opcionais para fiscal e financeiro. A folha e o fechamento continuam integrados ao relógio empresarial. D+7 e D+30 representam prazos corridos, sem consolidação em lote semanal ou mensal.
- A verificação geométrica cobre 81 orientações de manobra por modelo. A inspeção visual é amostral. O mapa regional usa marcadores. O comportamento do turno clássico permanece separado.
- Os binários de prévia não possuem assinatura digital. Use os hashes da página da versão para conferir o download. O teste automático de extração não cria atalho nem instala o jogo permanentemente.
