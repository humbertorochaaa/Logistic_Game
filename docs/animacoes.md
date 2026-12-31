> **0.5.1** · Consulte [fluxo, animações, requisitos e testes atuais](Correcao_051.md). Os registros abaixo descrevem versões anteriores.

# Catálogo da Build 5

Cada linha mostra o ciclo local de um volume, antes dos modificadores da equipe e da instalação. A coleta executa o caminho inverso ao retornar à base. O ciclo de entrega no cliente permanece representado no mapa.

| Modelo | Segundos | Ação física em 0.5.0 |
| --- | ---: | --- |
| Moto | 3,60 | O auxiliar leva a caixa ao baú, levanta a tampa e baixa o volume pela abertura. O condutor aparece na moto quando a carga termina. |
| Utilitário | 2,55 | Tampa basculante, flexão junto à soleira e inserção horizontal. |
| Van | 2,35 | As duas portas giram para fora. O auxiliar alcança a fileira e organiza a carga. |
| VUC | 2,18 | A ponte conecta a soleira ao piso. O auxiliar avança sobre a ponte. |
| Leve | 2,45 | A plataforma recebe a caixa, sobe e alinha a carga à carroceria. |
| Médio | 2,30 | Paleteira, com opção de empilhadeira se disponível. |
| Pesado | 2,55 | Empilhadeira se há máquina e operador livres. Admite paleteira ou apoio manual em contratos que permitam. |

O gerador em `tools/sprites5.gd` produz sete sequências com 17 posições de abertura ou altura e uma paleteira independente. Os quadros de manobra vêm dos atlas da Build 4. Nos veículos fechados há uma vista automática das camadas internas durante a movimentação. Terminada a última caixa, o baú volta a ficar opaco.

Em `ordem.gd`, a retirada do estoque ocorre a 10% do ciclo de embarque. A 76%, o ID entra na posição reservada. No retorno de coleta, a caixa deixa o veículo a 24% e a entrega encerra a 90%. Fechar portas e liberar a saída requer terminar o ciclo. O teste visual pode ser refeito com `godot --headless -s tests/mostruario.gd`. Ele monta os sprites isolados com tempos normalizados, sem interface nem cenário.

---

# Catálogo de movimento da carreira • 0.4.0

| Ação | Estado | Duração a 1× antes dos modificadores |
| --- | --- | --- |
| Receber e organizar | Recebimento e conferência | 0,32 s por volume e 3 s para conferir |
| Separar e carregar | Carregando | 1,65 s por volume |
| Erguer pallet e alimentar esteira | Carga em estoque e equipamento ativo | Movimento cíclico enquanto houver tarefa e operador |
| Mostrar o baú | Carregando, aguardando saída e descarregando | Parede lateral com 10,5% de opacidade, teto com 4,5% |
| Fechar e entrar na avenida | Fechando | 0,9 s para a porta e 4,95 s de manobra |
| Circular pelo mapa | Em rota e retorno | 0,30 km por segundo de simulação, limitado à aresta |
| Entregar | Entrega | 0,32 s por volume |
| Retornar à doca | Estacionando de volta | 2 s de aproximação, 0,25 s de pausa e 2,7 s de ré |
| Descarregar coleta | Descarregando | 1,65 s por volume |
| Conciliar | Conciliação | 2 s antes do fechamento |

O jogo guarda o tempo da fase e o conteúdo do manifesto. A camada de desenho usa esses valores para escolher quadros e posições. O número de caixas ilustradas na estante é limitado pelo tamanho do sprite. A movimentação dentro do galpão é ilustrativa e ainda não calcula desvios de cada móvel.

---

## Referência das edições anteriores e do turno clássico

# Catálogo de animações

As durações de trabalho abaixo consideram a velocidade 1×, sem melhorias. Os eventos pertencem à simulação. Os quadros e efeitos visuais acompanham os dados sem alterar o estoque.

| Elemento | Ação e duração | Origem dos quadros |
| --- | --- | --- |
| Empilhadeira | Elevação 1,85 s, encaixe e coleta 0,70 s, recuo 2,40 s | lift0 a lift15, garfos e cilindros desenhados em altura |
| Empilhadeira | Giro 1,80 s, espera pela base livre, avanço 1,75 s, depósito 1,05 s | Ângulo interpolado, palete preso ao centro dos garfos |
| Empilhadeira | Retorno 1,70 s, giro 1,80 s, aproximação 1,65 s | Alternância de orientação, com sinalizador âmbar |
| Palete | Ocupação de zero a seis volumes | palete0 a palete6, base liberada no último volume |
| Separação | Pega aos 0,50 s, coloca aos 1,86 s e volta até 3,25 s | Equipe 0, capacete amarelo |
| Carregamento | Pega aos 0,32 s, entrega aos 1,82 s e volta até 3,15 s | Equipe 1, capacete laranja |
| Inventário | Percorre a reserva e confere em ciclos de 12 s | Equipe 2, pose de coletor e agachamento |
| Inspeção | Percorre a lateral das esteiras em ciclos de 8 s | Equipe 3, capacete branco |
| Escritório | Alterna repouso e operação do terminal a cada 4 s | Equipe 4, capacete verde |
| Linha em U | Roletes avançam com o motor e caixas respeitam distância mínima | esteiras, caixa0 a caixa6, traços e setas |
| Leitor | Confirma uma leitura por caixa ao cruzar a posição 28 | leitor, feixe e indicador verde |
| Caminhão | Sinalização intermitente com ciclo de 1,30 s | caminhao e pontos de luz |
| Canal | Ondas, aves e rebocador acompanham o relógio da cena | porto, rebocador e desenho procedural |

## Folha da equipe

O atlas `art/equipe.png` tem 672 × 960 pixels, com 14 colunas e 20 linhas de células de 48 × 48. A origem dos pés fica em (24, 41). Cada personagem utiliza quatro linhas para as diagonais superior esquerda, superior direita, inferior esquerda e inferior direita. Os índices começam em zero.

| Colunas | Função |
| --- | --- |
| 0–5 | Repouso e passada sem volume |
| 6–11 | Passada com encomenda |
| 12 | Flexão para pegar ou conferir |
| 13 | Braço com coletor ou operação do terminal |

A pausa congela todos os ciclos. O jogador ainda pode aproximar e deslocar a câmera para conferir uma posição dos garfos ou a troca de posse de uma encomenda.

## Novos estados do veículo

A aproximação dura 1,25 s. O comando de abertura troca o baú completo pelo assoalho, parede de fundo, lateral com opacidade de 10,5%, teto a 4,5% e batentes. Depois a equipe ocupa a posição reservada. Lia parte da esteira, passa pela porta e se posiciona no piso em frente à coluna de destino, inclusive se a caixa estiver no nível superior. A projeção acompanha o tamanho do baú. Na descarga, Lia chega até o volume antes de retirá-lo, volta com ele até a doca e o estoque assume a devolução. Ao encostar na doca, a lateral fica transparente automaticamente. O fechamento demora 0,9 segundo. A carroceria fica opaca antes de o veículo começar a andar. O baú não altera o peso, a posição ou a contagem.

A vista da rota atualiza o marcador com a distância acumulada em cada trecho. As entregas retiram uma unidade de cada vez a partir do acesso traseiro. No retorno, o estado de descarga reposiciona a equipe e retira uma unidade pendente a cada 1,65 s. Na versão atual a empilhadeira entrega os paletes na base de separação. A entrada no caminhão é por caixa. O corte do baú é uma vista 2.5D e pode haver oclusão visual entre caixas. Consulte o diagrama de posições em Expedição para ver os níveis.

Os regimes de jornada e produtividade afetam a duração dos ciclos. Ações de auditoria e digitação representam tarefas contínuas do terminal. Não há simulação individual de cada dedo ou de cada tela administrativa.
## Manobra do pátio

| Sequência | Duração simulada | Representação |
| --- | --- | --- |
| Primeiro encaixe | 1,25 s | Ré curta no alinhamento da doca. |
| Partida pela avenida | 4,95 s após o fechamento | Avanço, arco de raio 80 e movimento na faixa de sentido positivo do eixo X, em Y = 260. |
| Chegada | 2 s | Aproximação pela avenida no mesmo sentido do tráfego e desaceleração. |
| Troca de marcha | 0,25 s | Parada à frente da entrada. |
| Entrada de ré | 2,70 s | Recuo pela curva até a plataforma e abertura automática da lateral. |

As folhas `curva.png` e `curva_moto.png` reúnem 81 vistas de cada veículo. Os quadros são gerados a partir da geometria do modelo local. A simulação controla a passagem entre doca, via local e mapa regional. A câmara acompanha a manobra quando centralizada.
