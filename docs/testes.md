> **0.5.1** · Consulte [fluxo, animações, requisitos e testes atuais](Correcao_051.md). Os registros abaixo descrevem versões anteriores.

# Testes da Build 5 • Carreira 0.5.0

Godot 4.8.stable.official.6b1d9928d. Linux x64 em modo sem janela. Na rodada final, as 19 rotinas abaixo terminaram com código zero, sem erros de script ou falhas registradas. A verificação por imagem foi limitada à montagem de sprites. O vídeo compara os mecanismos com as durações ajustadas e não é uma gravação do cliente Windows.

| Rotina em tests/ | Evidência obtida |
| --- | --- |
| build5.gd | Os sete modelos completaram transporte e coleta. Foram 5.539 composições verificadas e 72 recargas. O teste compara o estado serializado, a posse das caixas, a opacidade da lateral e a capacidade. A moto recusou peso, volume e dimensão excedentes. |
| build5.gd, concorrência | Três docas instaladas e ocupadas simultaneamente, três carregamentos em paralelo, quarto contrato aguardando e outra filial em serviço. Os cinco contratos terminaram com estoque liberado. Verificação de prioridade e exclusividade de motorista, auxiliar, operador, veículo, corredor e baia. |
| build5.gd, caixa | Na amostra da van, houve liquidação D+2 e um único fechamento com R$ 65 de tributos. O saldo de R$ 390.847 correspondeu ao capital somado às movimentações. O teste usa R$ 500 mil e pedidos controlados para isolar cenários. |
| patio5.gd | 25.270 amostras de aproximação e saída. Verificação em cinco eixos de pátio, sete veículos, duas direções e 361 instantes. O teste mede continuidade, limites do pavimento e sobreposição com retângulos de caminhões em baias adjacentes. |
| guia5.gd | As 15 etapas e o estado final foram alcançados pelo controle da interface. Capital R$ 65 mil, locação, prateleira, doca, auxiliar, motorista, utilitário, CT-00011, emissão, autorização, mapa, resumo, contrato concluído, fiscal e imóveis. Saldo R$ 48.985 e 45 XP. Testa também a pausa do guia, revisão, filtros, telas e a restauração do tutorial. |
| inicio.gd e interface4.gd | Nova carreira sem ativos, clássico por escolha explícita, navegação pelas 13 seções e filtros em 960 × 540, 1366 × 768 e 2560 × 1440. |
| carreira.gd e modalidades.gd | 12 contratos para atingir nível 2 com 538 XP, 12.029 checagens parciais e 23 recargas. As 12 modalidades foram exercitadas. Para isolar os níveis avançados, a rotina de modalidades usa patamares abreviados e confiança preparada. |
| fluxo.gd, controles.gd, mapa.gd, ciclo.gd, negocio.gd, persistencia.gd, filiais.gd, revisao.gd, roteiros.gd, telas.gd, manobras.gd e continuidade.gd | Regressões do terminal, mapa de 44 nós e 48 trechos, três regimes, filiais, recuperação, comandos e rotas. A continuidade do clássico completou 135 viagens e cinco fechamentos. |

### Verificação complementar dos pacotes

O pacote de LogisticsEmpire.exe abriu em inicio.tscn exibindo CARREIRA 0.5.0 e aguardando escolha. O argumento --verificar percorreu 22 cenas e chegou à progressão com 45 XP. As rotinas build5.gd e patio5.gd foram repetidas com o pacote incorporado ao executável.

A rotina migracao5.gd gerou arquivos no pacote da 0.4.1 nas fases Carregando, Fechando, Em rota, Estacionando de volta e Conciliação. Todos terminaram na 0.5.0 com 45 XP e um único faturamento. Um arquivo adicional da série 04 foi aberto pelo botão Continuar carreira. Os perfis de teste ficaram isolados dos salvamentos de uso comum.

### Repetição

Na raiz do projeto importado, execute `godot --headless --script tests/build5.gd`. Repita com guia5.gd e patio5.gd. Para a migração, rode o mesmo arquivo externo tests/migracao5.gd primeiro com --main-pack apontando para a 0.4.1 e depois para a 0.5.0 em um perfil de teste. No Windows, gerar.ps1 inclui a verificação gráfica do jogo no processo de recompilação. Esse caminho do PowerShell não foi executado no Linux.

### Validação ainda necessária

A instalação real, as permissões de gravação, o atalho da área de trabalho e a execução nativa em Windows 10 e 11 permanecem sem teste. O laboratório não fez uma sessão presencial com jogador iniciante.

---

## Regressão de abertura • 0.4.1

O teste tests/inicio.gd verifica o menu inicial sem o argumento de demonstração, as áreas dos botões em três resoluções, o cadastro sem galpão, o retorno ao menu, a fundação sem ativos e o acesso explícito ao modo clássico. Com arquivos de teste da versão 0.4.0, também valida a escolha de continuar e a confirmação de nova carreira. Os ensaios usam Godot 4.8 sem janela em Linux. A validação nativa no Windows permanece pendente.

---

# Relatório de validação • 0.4.0

Os resultados desta edição foram obtidos com Godot 4.8 estável para Linux em modo sem janela. O código do jogo foi exportado para Windows x64 com pacote incorporado. A leitura do pacote exportado na Godot executou 22 estados do terminal clássico e da carreira. O teste de despacho terminou com 45 XP no encerramento. A conferência de comandos não substitui uma revisão de pixels, som ou desempenho no Windows. Os resultados anteriores se referem às respectivas versões.

| Ensaio | Resultado |
| --- | --- |
| tests/carreira.gd | Começo sem ativos, compra e instalação, 10 contratos para o nível 2 com 515 XP. Foram 8.785 verificações com entregas parciais e 13 recargas no primeiro ciclo. O ensaio compara o estado serializado e impede um segundo encerramento. |
| Penalidades e caixa | Rescisão, prazo, avaria e extravio com zero XP. Um serviço de guarda pontuou antes da liquidação. O título foi recebido e o mês fechado. |
| tests/modalidades.gd | 12 modalidades, duas operações simultâneas, transferência de 24 volumes, renovação única e acesso bloqueado a Cubatão. O teste dos serviços avançados usa níveis abreviados, confiança preparada e um lance controlado para isolar as regras. Não representa uma campanha natural até o nível 5. |
| tests/interface4.gd | Fundação por clique, compra, instalação no piso, contratação, compra de utilitário, seleção da proposta, emissão manual, autorização, 13 seções e oito filtros. Verificação dos alvos em 960 × 540, 1366 × 768 e 2560 × 1440. |
| Turno clássico | Os seis roteiros registraram seis entregas cada. A execução prolongada completou 135 viagens e cinco fechamentos. A suíte de controles entra explicitamente no turno clássico após a inclusão da tela inicial. |

## Conferência no Windows

1. Abra o portátil sem argumentos. Confira cadastro e acentos em 100% e 150% de escala. Faça uma compra no Macuco e uma locação na Cidade Náutica. Alterne com Tab e confira a ausência de mar na segunda unidade.
2. Repita o roteiro de `jogar.md`. Observe o baú, a curva, a troca de telas, a rua e a ré. Confirme que a pontuação permanece parada na última entrega até o fechamento.
3. Feche o aplicativo durante uma viagem. Ao reabrir, confira o manifesto e o valor recebido. O instalador possui uma opção de atalho para conferir no Windows.
4. A verificação gráfica pode ser executada com `LogisticsEmpire.exe -- --verificar` em pasta gravável. Ela usa uma partida temporária. O instalador aceita `--headless -- --verificar`, que confere a instalação isolada sem criar atalhos.

---

## Referência das edições anteriores e do turno clássico

# Relatório de validação • versão 0.3.0

Ensaios locais no Windows 11 x64, Godot 4.8 estável, renderizador de compatibilidade e GeForce RTX 3070. Os testes recriam os dados e usam um perfil de compilação separado. O relógio do cenário inicia em 29/01/2025. Valores de frete e tempo do jogo não são métricas de transporte real.

## O que foi exercitado

| Arquivo de teste | Cenário e critério | Resultado no ambiente de desenvolvimento |
| --- | --- | --- |
| tests/filiais.gd | Faixa, sentido, curva, chegada e ré das sete categorias, abertura automática, imóvel vazio, colisões, saldo, transferência, aquisição, devolução e migração. | Passou. |
| tests/fluxo.gd | Regressão da operação da versão 0.1, com a classe base e os movimentos de paletes e caixas. | Passou. A liquidação por entrega pertence à nova classe. |
| tests/controles.gd | Entrada de câmera, painel, comandos de ritmo e destino. | Passou. |
| tests/mapa.gd | Duas divisas municipais, sete registros, projeção inversa, ligações do grafo e cache limitado a 64 setores. | Passou com 44 nós e 48 trechos. |
| tools/importar.mjs --teste | Amostra local de importação e limpeza de atributos. | Passou com Node. Uma amostra não comprova cobertura territorial. |
| tests/ciclo.gd | 36 mil passos de 1/60 s. Aluguel, transferência de seis volumes, duas cidades, carga sem posições repetidas, peso, extrato, caixa, competência e manifesto. | Passou com quatro viagens, um fechamento e tributos positivos. |
| tests/negocio.gd | Lote manual de 24 volumes, recusa de excesso, emissão, cancelamento, saída, retorno, bloqueio de imóveis, compra, financiamento e limites das sete classes. | Passou. A compra usa aporte no próprio teste. |
| tests/negocio.gd | Três regimes em dados controlados, repetição do mesmo título e do encerramento, falta de saldo, passagem de mês e quitação. | Passou sem segunda cobrança. Não é uma homologação fiscal. |
| tests/persistencia.gd | Cinco gravações entre carga, rota, retorno e troca de mês. Após cada restauração, mais 120 passos em paralelo com a operação sem interrupções. | Os campos persistidos coincidiram nas cinco comparações. |
| tests/telas.gd | Desenhar e testar o centro do botão de cada uma das 12 abas em 1366 × 768. Exercitar comandos e avançar o calendário até a pausa automática. | Passou com o segundo mês fechado em 02/2025. |

## Regressões e campanha da revisão

- **Doca e afastamentos.** tests/revisao.gd verificou recusa na terceira caixa, inclusive após salvar e restaurar, emissão em andamento, cancelamento, nova viagem, valores negativos e placas. Também exercitou o retorno do motorista, substituição por outro funcionário e preservação da saída manual. Nenhuma falha.
- **Seis roteiros.** tests/roteiros.gd seguiu os seis trajetos com seis volumes cada. Em cada um foram verificados continuidade dos trechos, ordem da carga, destino dos volumes, travamento da escolha após emissão, distância do veículo ao ponto de entrega, retorno e restauração em movimento. O teste de moto verificou a entrega de um único volume no ponto final.
- **Navegação.** tests/telas.gd verificou a seleção de uma caixa na grade, mudança de roteiro, acompanhamento do veículo, abertura do imóvel por marcador e os botões das doze abas. Também testou aluguel por clique, compra, mudança de posição, cancelamento, alternância, frete e acesso à grade e à loja em 960 × 540, 1366 × 768 e 1536 × 864.
- **Compatibilidade.** Dois salvamentos do ensaio anterior, em retorno de viagem, foram abertos no Windows. Cada um continuou por mais três viagens. Esses arquivos de teste locais são opcionais. A suíte também exercita o formato antigo removendo do cenário de teste os campos novos.
- **Continuidade.** tests/continuidade.gd avançou 1.020.000 passos. No cenário de teste, a empresa alugou ST-02, transferiu mercadorias e acumulou recursos para comprar a unidade e ampliá-la em 27/05/2025, sem aporte artificial. Até 20/06/2025, o cenário concluiu 135 viagens e cinco fechamentos, conferiu o saldo e passou por gravações e restaurações intermediárias. As datas são do calendário simulado. O roteiro de teste executa essas decisões em nome do jogador.

## Como reproduzir a verificação de entrega

Execute `.\gerar.ps1` na raiz do projeto extraído em uma pasta gravável. A verificação opcional do importador é feita com `node tools/importar.mjs --teste`. O script de compilação recusa erros de script, falhas dos testes ou falha de exportação. Veja os registros de cada etapa em build/ e os arquivos de distribuição em build/0.3.0/.

O modo `LogisticsEmpire.exe -- --verificar` abre a versão exportada, captura terminal, carga, painel, mapa, retorno, fechamento, manobra, avenida, loja e filiais na pasta do binário e sai. A execução normal é interativa. O modo `LogisticsEmpire_Setup.exe --verificar` exercita a extração em área temporária, verifica a integridade do jogo e o atalho de teste, sem instalar para uso permanente. Confira teste_instalador.log. A verificação do hash identifica o arquivo extraído e não substitui uma assinatura digital.

## Pontos para validação adicional

- Em um computador limpo, instalar, atualizar e remover pelo Windows. Conservar os arquivos de partida. Verificar SmartScreen e DPI em outros monitores.
- Rodar em Windows 10 x64 e em GPUs integradas. Esses ambientes não fizeram parte da bancada.
- Exercitar falta de espaço e falha de energia durante gravação, campanhas longas e combinações raras de sinistros. Não há garantia de migração entre futuras versões.
- Conferir cada segmento cartográfico com dados de campo, validar o cadastro imobiliário e revisar o modelo econômico e fiscal antes de uso comercial. Os testes não certificam direito de circulação ou valor tributário real.
