# Arte adicional da Build 5

A arte aprovada foi mantida. O novo atlas `art/mecanismos5.png` combina 119 quadros originais de 160 × 160 pixels com pivô em (80, 80). Cada linha corresponde ao índice de um modelo e cada coluna a uma posição de abertura ou elevação. A paleteira usa `art/carrinho5.png`. A composição preserva o filtro de vizinho mais próximo, o laranja e o azul do terminal. As áreas de piso M, TR e EX indicam moto, triagem e expedição. O piso de circulação sobrepõe o canteiro original quando a operação usa a frente do imóvel.

---

# Identidade da carreira • 0.4.0

Mantivemos a projeção 2:1, os sprites da versão 0.3 e o filtro de vizinho mais próximo. O canal e o rebocador aparecem no Macuco. A Vila Mathias, o Centro de São Vicente e a Cidade Náutica usam fundos urbanos diferentes. Na carreira, o piso do Macuco recebe o letreiro do bairro sobre a estrutura vazia. A equipe e os equipamentos aparecem após as compras.

A loja combina os sprites originais com módulos desenhados por coordenadas isométricas em `cenario.gd`. Madeira clara identifica as prateleiras manuais. Aço, laranja e turquesa marcam bancada, arquivo, paleteira e pórtico automático. Na planta, verde identifica espaço possível e vermelho indica sobreposição ou posição inválida.

A marca da transportadora usa as iniciais do nome fantasia, três desenhos e seis cores. Cada cliente tem sigla, cor, segmento e local de atendimento, com uma representação esquemática da atividade no mapa.

---

## Referência das edições anteriores e do turno clássico

# Direção de arte | Pátio da Costa Express

## Composição

O canal enquadra o fundo do terminal do Macuco. A parede esquerda identifica Santos, o caminhão laranja ancora a doca junto à rua e a estante A2 marca o início da movimentação. O espaço vazio em torno da empilhadeira delimita o raio da manobra. A esteira em U permite acompanhar a encomenda até ela regressar à borda frontal do galpão.

A referência visual foi usada para orientar escala e clima de um diorama de gestão. Todos os elementos gráficos deste projeto foram desenhados com primitivas próprias, incluindo glifos das placas, veículos, uniforme, carga, vegetação e ícone. Nenhum arquivo gráfico do jogo de referência integra o pacote.

## Projeção e camadas

O campo de 1600 × 960 pixels inclui margem para arrastar a câmera. A base visível é próxima de 960 × 540. A projeção isométrica usa **u = 458 + 2(x − y)** e **v = 118 + x + y − z**. A origem é o canto interno do armazém. A rua está 12 pixels abaixo do piso. A grade é 2 para 1.

A ordem geral é água e pátio, rebocador, edifício, estantes, vegetação da frente, ocupação dos níveis, equipe, elevador de carga, linha e caminhão. Nos garfos, a relação de profundidade muda conforme a direção da máquina. A grade do mundo usa filtro de vizinho mais próximo. O HUD é independente e usa filtragem linear para manter a leitura em escalas fracionárias.

| Cor | Código | Uso |
| --- | --- | --- |
| Azul de aço | #172C40 | Contornos e sombra profunda |
| Petróleo | #102939 | Painéis e hierarquia da interface |
| Verde de cais | #168588 | Estruturas e leitor |
| Menta | #60E8BB | Confirmação e progresso |
| Amarelo | #FFC141 | Capacetes, segurança e máquina |
| Laranja | #E25835 | Caminhão e travessas das estantes |
| Marfim | #FFF4D8 | Reflexos, fitas e letreiros |

## Editar a arte

A oficina em `tools/` grava texturas PNG sem dependências externas de desenho. Pixels.cs define projeção, primitivas e a paleta das encomendas. Port.cs desenha o ambiente. Galpao.cs monta o armazém, a estante e a linha. Movel.cs cria o caminhão e as 16 orientações da empilhadeira. Pessoas.cs desenha o atlas da equipe e o ícone. A semente 155 mantém as variações reproduzíveis.

Edite o gerador ou os sprites finais. Rodar a oficina novamente substitui os PNG gerados. Para preservar retoques manuais, guarde-os em uma textura independente.

## Camadas do marco 0.2

Os PNG originais da primeira versão foram preservados. Os novos arquivos piso_ativo e racks_ativos retiram as caixas fixas. O gerador grava em data/reservas.json a lista de 69 pontos. O jogo só desenha as posições ainda ocupadas e sobrepõe longarinas.png. O transporte para outra unidade remove o volume correspondente da vista.

| Família | Texturas e uso |
| --- | --- |
| Terminal | porto, frente, piso_ativo, racks_ativos, longarinas, rebocador |
| Operações | equipe, lift0–15, palete0–6, caixa0–6, leitor e esteiras |
| Veículo principal | chassi, rodas, cabine, assoalho, paredes, lateral, teto, portas, bau_fechado |
| Carga | volume0–4 representam mercadorias no compartimento. A arte é escalada por classe de veículo. |
| Frota compacta | moto e moto_bau. Van e utilitário usam uma versão reduzida da família de baú. |
| Mapa | urbano0–3, pictogramas próprios de construções, semáforo e ponte. Os símbolos não marcam imóveis negociáveis. |

As formas dos veículos usam cores da Costa Express. As variações de envelope físico para cada classe não significam sete designs de carroceria independentes. O interior das filiais e mudanças de layout por construção não foram desenhados nesta versão.
## Bairros e instalações

O Macuco usa a composição portuária, com canal, rebocador e contêineres. Para Vila Mathias, a rua de fundo tem casas e sobrados com telhados cerâmicos. O Centro de São Vicente usa uma frente comercial de vários andares, marquises e lajes técnicas. A Cidade Náutica combina construções baixas, jardins e palmeiras. Os bairros são interpretações visuais. A localização dos imóveis no mapa é aproximada.

As camadas `bairro1` a `bairro3` contêm ruas e fachadas. Os sprites `vazio1` a `vazio3` incluem piso, pilares, paredes e letreiros. Cada peça da loja recebe um sprite independente. Na montagem, verde indica encaixe permitido, vermelho indica conflito e amarelo identifica uma peça instalada. A ampliação aumenta a área útil de gestão sem mudar o desenho da fachada.
