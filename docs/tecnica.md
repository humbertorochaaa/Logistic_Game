> **0.5.1** · Consulte [fluxo, animações, requisitos e testes atuais](Correcao_051.md). Os registros abaixo descrevem versões anteriores.

# Arquitetura da versão 0.5.0

A cópia de desenvolvimento veio do arquivo-fonte publicado da 0.4.1. O menu, os dados geográficos, as tabelas tributárias, os sete modelos, as 12 modalidades e os sprites originais foram mantidos. A campanha e o turno clássico têm fluxos independentes. As alterações da Build 5 se concentram na carreira.

| Módulo | Decisão |
| --- | --- |
| patio.gd | Lê a planta da unidade. A coluna e a largura determinam o eixo da baia. A fachada aponta para +Y. Verifica espaço, aproximação, corredor imediato, disponibilidade, compatibilidade, prazo, urgência e retorno. |
| carreira.gd | O conjunto ativos segue operando a 60 passos por segundo. A chave ativo de cada unidade identifica o contrato em foco. Ele pode ser alternado sem deslocar os demais. |
| mercado.gd | Previne dupla alocação do veículo ou motorista e reserva capacidade de armazenamento para pedidos a receber. Verifica slots, volume, peso e medidas por eixo sem girar caixas. |
| ordem.gd | Controla recebimento, triagem, emissão, fila, reserva, manobra, custódia por ID, rota, retorno, conciliação e XP. A mercadoria ocupa o fundo antes da porta e alterna as colunas. A entrega usa a ordem inversa. |
| manobra.gd | Conecta a posição real da doca à faixa Y = 260, com frenagem, espera, ré, alinhamento e curva. O corredor comum aceita só uma manobra por vez em cada imóvel. |
| embarque.gd | Compõe uma lista de sprites a partir de fase, manifesto, tempo e equipamento alocado. Não movimenta estoque nem dinheiro. |
| caixa.gd e financeiro5.gd | Mantêm o razão, registram a origem do gasto e calculam indicadores e séries. A visualização não lança receitas. |
| diretoria.gd e guia5.gd | O rodapé lê as pendências reais, destaca o controle correspondente e permite abrir uma explicação de cada etapa. |
| partida.gd | Grava arquivos 05 com cópia anterior. Na ausência deles, tenta os arquivos 04. Migra campos de equipe, reservas, catálogo e manifesto. |

O cálculo de estoque e de caixa continua no passo de simulação mesmo quando outra filial está aberta. Trocar de aba não inicia uma segunda simulação. A primeira operação de uma unidade nova precisa ser equipada pelo jogador.

---

## Entrada da 0.4.1

O ponto de entrada do projeto é inicio.tscn. Somente a escolha de um modo cria galpao.tscn. O cadastro oculta o cenário, pausa a simulação e exige confirmação se um salvamento automático será substituído. A retomada nunca usa o turno clássico como alternativa em caso de erro. O argumento de teste --verificar percorre a cena de entrada antes das 22 verificações de jogo.

---

# Carreira • Godot 4.8 • 0.4.0

A carreira é um módulo opcional de `Empresa`. O passo fixo de 1/60 s continua em `empresa.gd`. Em uma carreira fundada, o passo vai para `carreira.gd`, que coordena calendário, imóveis, quadro de pessoal, equipamentos e contratos. O fluxo legado usa a mesma cena e o controlador anterior.

| Componente | Responsabilidade |
| --- | --- |
| data/carreira.json | Catálogo, economia, preços, parâmetros por item, tipos, nível mínimo, faixas de XP e confiança |
| src/mercado.gd | Rodadas, concorrência, orçamento, projeção fiscal e validação de acesso, estoque, equipe, prazo e frota |
| src/ordem.gd | Aceite, reserva, manifesto, viagens, guarda, transferência, falha e conciliação |
| src/carreira.gd | Propriedades, contratações, patrimônio, atualização dos serviços simultâneos e seleção do manifesto visível |
| src/diretoria.gd | Cadastro e 13 seções de gestão. Encaminha comandos. O desenho não movimenta caixa ou XP |
| src/cenario.gd e src/atlas.gd | Texturas locais, posição, porta, carga e representação do percurso em metros |
| src/partida.gd | Estado dos módulos, IDs, relógios, compromissos, série fiscal, gerador aleatório, arquivo temporário e cópia anterior |

O índice das modalidades segue a ordem de `tipos`. A ficha de item contém nome, preço, capacidade, kWh mensais, manutenção e índice de pré-requisito. As dimensões da grade ficam em `Planta.MEDIDAS`. Os parâmetros de impostos estão em `data/fiscal.json`. Para rebalancear, edite os dados e reexporte. Preserve a ordem dos índices usados nos jogos salvos.

## Integridade e prazos

Cada unidade aceita uma operação por vez. Uma transferência reserva também o destino. A verificação seleciona o maior veículo compatível com os acessos e com a rota. A distribuição pode parar em um vértice intermediário. A coleta sai vazia e descarrega no retorno. Na transferência o estoque segue no destino por um dia até a retirada pelo cliente. O armazenamento termina com a liberação dos volumes. Cada ciclo recorrente exige no mínimo três viagens.

Apenas o fechamento altera XP. O contrato precisa estar ativo, na fase final, com manifesto vazio, documentos, quantidades e viagens conciliadas. A rotina registra o identificador em `encerrados` e o faturamento usa a chave única do contrato. A leitura do arquivo verifica a soma do XP, nível, fechamentos e reservas ativas. As ofertas recusadas e vencidas saem da lista vinte dias após o vencimento. A integridade local cobre a execução normal e as recargas. Arquivos adulterados e migrações arbitrárias não são suportados.

O cenário do terminal clássico é mantido para consultar saves da versão 0.3. Uma gravação antiga sem `cia` usa esse caminho. A carreira foi reconstruída a partir do pacote da 0.3.0 depois da troca de ambiente. Ao testar, use outra pasta de fontes para preservar uma eventual cópia local em desenvolvimento.

---

## Referência das edições anteriores e do turno clássico

# Arquitetura da versão 0.3.0

A análise da versão 0.1 encontrou um passo fixo de 60 Hz, uma cena desenhada em Node2D e um painel em camada independente. A liquidação anterior era feita no carregamento e o caminhão era uma textura única. O novo modelo especializa a operação existente e substitui a liquidação por eventos de entrega. A cena e o atlas da equipe continuam os mesmos.

| Componente | Responsabilidade |
| --- | --- |
| operacao.gd e empresa.gd | A classe base conserva o ciclo de palete, as esteiras e as tarefas da equipe. Empresa integra o turno, posse dos volumes, sinistros, expedição e retorno. |
| estoque.gd | Identificadores, atributos, posição, histórico individual, recebimento e reserva de custódia. |
| malha.gd e atlas.gd | Projeção, setores, cache e Dijkstra. A segunda classe desenha a vista regional. |
| roteiros.gd | Constrói as duas pernas de cada percurso pelos vértices das ruas. A alocação distribui primeiro os volumes do ponto final, perto da cabine. Os da primeira parada ficam acessíveis pela traseira. |
| manobra.gd | Posição do eixo, direção, tempo de aproximação, curva e ré no acesso à avenida. |
| planta.gd | Grade, dimensões dos objetos, espaço de operação reservado, colisões e migração de equipamentos. |
| patrimonio.gd | Unidades, pessoal, condição de ativos e contratos. |
| frota.gd e transito.gd | Capacidade, posições, estados da viagem, marcha e ocorrências. |
| caixa.gd e fiscal.gd | Eventos financeiros, obrigações, relatório e documentos. |
| partida.gd | Serialização dos estados e restauração do gerador de números. |
| cenario.gd | Desenho do terminal e escolha de poses. Calcula a projeção visual a partir da tarefa. Não altera o inventário. |
| painel.gd, central.gd e jogo.gd | Entrada, botões, relógio, camadas, persistência e navegação pelas doze telas. |

Cada passo consome 1/60 s. Um quadro atrasado contribui com até 0,10 s antes da multiplicação de velocidade. A opção de avançar ao mês processa os passos da operação, inclusive viagens e caixa. A câmera e o estado de transparência não interferem na ocupação. A linha percorre 178 unidades, curvas nas posições 55 e 98 e leitura em 28. O afastamento mínimo é 14. A base começa com cinco volumes e a esteira com sete. A2 tem três paletes de seis. A recepção cria novos IDs e atravessa conferência, identificação, registro e triagem conforme o tempo de reposição, sem encenar uma segunda doca de entrada.

A gravação serializa variantes de dados sem carregar objetos executáveis. Os dados geográficos, as posições fixas e as tabelas fiscais são reconstruídos da versão distribuída. Antes de trocar o arquivo, escreve um temporário e mantém uma cópia anterior. A restauração reconecta as referências aos documentos pendentes, guarda o estado do sorteio e valida caixa e base. Os dois espaços são independentes. A restauração aceita partidas 0.2.0 sem os campos de recusa, emissão pendente e roteiros por cidade. O resumo de viagem antigo conserva a distância pendente para a volta. A versão nova usa os nós de parada e o identificador do roteiro. Uma partida ou um pedido manual de saída jamais é aceito com motorista indisponível. O programa abre o automático. A gravação ocorre no fechamento da janela e a cada 25 s simulados, ou 250 s durante o avanço rápido. Um encerramento forçado pode perder o intervalo desde a última gravação.

O exportador usa Godot 4.8 estável, OpenGL de compatibilidade, modelo Windows x86_64 e pacote embutido. Os arquivos originais do editor e do modelo são copiados para a área de compilação. O utilitário de marca altera só essa cópia. O setup, compilado em C# para .NET Framework, confere o binário extraído contra o SHA-256 gerado na compilação.

## Caminho para distribuição

Os arquivos de jogo são independentes do instalador, o pacote está versionado e a partida fica no diretório do usuário. O programa funciona sem rede e sem Steam. Faltam revisão de marcas e dados, assinatura de código, testes em máquinas limpas, suporte formal a migrações de saves, empacotamento de depots e eventual integração com Steamworks. Não há publicação, telemetria nem comunicação governamental.
## Unidades na versão 0.3.0

A unidade ativa fica em `empresa.unidade`. Cada registro em `pat.unidades` guarda sua própria lista `planta` com o índice do item e uma coordenada inteira. A área útil e a grade de 8 × 6 módulos são restrições diferentes. A grade representa locais de montagem. A peça é validada pelo domínio antes de debitar o caixa. Os móveis da operação inicial são fixos e há vagas reservadas para acréscimos. O sistema mantém a produção e os fretes em andamento ao trocar a vista. A camada gráfica converte a posição do mouse para o piso após aplicar o inverso da câmera.

Partidas da série 0.2 sem planta recebem posições livres para itens existentes, sem novo débito. Se o inventário antigo superar as vagas físicas, a contagem financeira e operacional é preservada e a planta só mostra os itens que couberem. A antiga preferência de opacidade é ignorada. O modelo de manobra fornece a posição traseira, o vetor de direção e o ângulo. A cena seleciona o quadro, aplica a perspectiva e acompanha a ação na vista inicial e na vista da doca.
