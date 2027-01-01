<p align="center">
  <img src="art/icone.png" width="72" alt="Caixa dourada, símbolo de Logistics Empire">
</p>
<h1 align="center">Logistics Empire</h1>
<p align="center"><strong>Baixada Santista</strong><br>Simulação e estratégia em pixel art isométrica na Baixada Santista</p>
<p align="center"><strong>0.6.1 em teste</strong> · Windows 10 e 11 x64 · Português do Brasil · Offline</p>

Você começa com dinheiro em caixa e uma decisão. Vale comprar um galpão no Macuco ou alugar uma unidade na Náutica e investir a diferença em veículos? Monte a equipe, receba os pedidos dos clientes e acompanhe cada caixa da doca até a entrega.

## Baixar para Windows 10 e 11 • 64 bits

**[Instalador 0.6.1](https://github.com/humbertorochaaa/Logistic_Game/releases/download/v0.6.1-teste.1/LogisticsEmpire_Setup_0.6.1.exe)** · **[Portátil 0.6.1](https://github.com/humbertorochaaa/Logistic_Game/releases/download/v0.6.1-teste.1/LogisticsEmpire_0.6.1.exe)**

Escolha um arquivo. O instalador inclui o jogo e o manual. O portátil abre direto. Confira **CARREIRA 0.6.1** no menu inicial. Os executáveis são de teste e não têm assinatura digital.

Se preferir, abra a [página da versão 0.6.1](https://github.com/humbertorochaaa/Logistic_Game/releases/tag/v0.6.1-teste.1) e expanda **Assets**. A opção **Code → Download ZIP** baixa o projeto para desenvolvimento.

## Carreira 0.6.1 • branch teste

[Atlas da 0.6.1, controles e fontes](docs/Fontes_061.md) · [Guia de expedição da 0.6.0](docs/Atualizacao_060.md) · [Compilar para Windows](docs/desenvolvimento.md) · [Hashes dos downloads](https://github.com/humbertorochaaa/Logistic_Game/releases/download/v0.6.1-teste.1/SHA256SUMS-0.6.1.txt)

Com fiscal, financeiro e computador, a equipe libera a saída assim que a carga, os documentos e as condições comerciais estiverem em ordem. Em **Automação e obras**, configure a unidade, construa um mezanino ou centralize os departamentos. Em **M → Toda a região**, explore os nove municípios. Use **Buscar rua** para localizar uma via e **Relevo** para alternar entre altimetria, zoneamento costeiro e unidades de conservação. Consulte **Travessias** para conferir os horários e a opção de balsa entre as bases de Guarujá e Bertioga.

Vias © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright) sob ODbL, via Geofabrik. Relevo Mapzen, ZEEC da SEMIL/SP e CNUC do MMA. As imagens abaixo mostram a versão 0.6.0. O atlas da carreira é uma simulação offline.

| Galpão administrativo | Rede regional |
| --- | --- |
| [![Escritório](docs/previas60/escritorio.png)](docs/previas60/escritorio.png) | [![Mapa](docs/previas60/regiao.png)](docs/previas60/regiao.png) |

Acesse **Gestão → Operação → Paletes** para conferir a carga, do primeiro volume até a descarga na filial. A aba **Fiscal** identifica quem autorizou o serviço e separa a nota do cliente dos documentos da transportadora. O mapa mantém as cores da frota própria. No Macuco, o cargueiro segue pelo canal externo.

| Frota | Expedição |
| --- | --- |
| [![Garagem](docs/previas53/garagem.png)](docs/previas53/garagem.png) | [![Carga na doca](docs/previas53/interno.png)](docs/previas53/interno.png) |

Para testar no editor, abra o projeto desta branch com Godot 4.8 e pressione F5. [Versões anteriores](https://github.com/humbertorochaaa/Logistic_Game/releases)

## Sua primeira entrega

<img align="right" src="art/caminhao.png" width="220" alt="Caminhão da Costa Express em pixel art">

1. **Escolha o endereço.** Com R$ 65 mil, alugue o ST-01 no Macuco para reservar capital de giro.
2. **Monte o galpão.** Abra a loja com **L**. Instale prateleira, área de triagem, bancada de conferência, área de expedição e uma doca na última fileira. Deixe a doca em uso misto. Instale um computador. A estação já inclui os móveis.
3. **Contrate e compre.** Em **G**, contrate um auxiliar, um motorista, um assistente fiscal e um analista financeiro. Compre um utilitário e confira a prontidão da unidade.
4. **Receba a carga.** Em **C**, aceite um transporte local. Abra **Recebimentos** e acompanhe o veículo do cliente pela placa **EX**. A equipe descarrega e confere os volumes.
5. **Despache e confira o resultado.** Observe o carregamento e a liberação automática. Sem analista financeiro, autorize a saída manualmente. Acompanhe a rota com **M**. Depois do retorno, abra **Contratos → Concluídos** e clique no saldo para consultar o resultado.

Se o pedido parar, clique no indicador de prontidão do galpão e abra **Gestão → Docas e fila**. Uma baia ocupada, um funcionário indisponível ou um documento pendente podem segurar a viagem.

## Controles

| Tecla | Ação | Tecla | Ação |
| --- | --- | --- | --- |
| **L** | Loja | **G** | Gestão |
| **C** | Contratos | **M** | Mapa |
| **Tab** / **Shift + Tab** | Alternar unidades | **Home** | Centralizar a câmera |
| **Roda do mouse** | Zoom | **WASD** | Mover a câmera |
| **Espaço** | Pausar | **1**, **2**, **4** | Velocidade |
| **F5** / **F9** | Salvar e carregar | **F11** | Tela cheia |

## Partidas salvas

Os arquivos ficam em `%APPDATA%\LogisticsEmpire`. A 0.6.1 usa `carreira060.sav` e `manual060.sav`. Se não encontrar essa edição nem o backup, procura 054, 053, 052, 051, 05 e 04 nessa ordem. Mantenha uma cópia antes de atualizar. Para retomar o jogo use **Continuar carreira**. Contratos anteriores à 0.5.1 podem entrar em **Regularização**. [Voltar à prévia 0.5.4](https://github.com/humbertorochaaa/Logistic_Game/releases/tag/v0.5.4-teste.1).

## Documentação e desenvolvimento

| Para quem quer… | Onde começar |
| --- | --- |
| Aprender a jogar | [Guia do jogador](docs/jogar.md) · [Economia e riscos](docs/economia.md) |
| Entender a nova logística | [Correções, regras e testes da 0.5.1](docs/Correcao_051.md) · [Registros](docs/registros/051/) |
| Conhecer o cenário | [História](docs/lore.md) · [Mapa e fontes](docs/geografia.md) · [Simulação fiscal](docs/legislacao.md) |
| Explorar os gráficos | [Direção de arte](docs/arte.md) · [Catálogo de animações](docs/animacoes.md) |
| Abrir o código ou gerar os executáveis | [Preparar o Godot 4.8, compilar e testar](docs/desenvolvimento.md) · [Histórico](docs/historico.md) |

O desenvolvimento acontece na branch [teste](https://github.com/humbertorochaaa/Logistic_Game/tree/teste). A [main](https://github.com/humbertorochaaa/Logistic_Game/tree/main) fica reservada para versões aprovadas.

Na versão 0.5.2, as 22 rotinas passaram em Linux com Godot 4.8. O [teste dos downloads no Windows x64](https://github.com/humbertorochaaa/Logistic_Game/actions/runs/53073837958/job/164347640584) conferiu os dois arquivos publicados, a progressão da carreira e a extração do instalador em modo sem janela. A validação gráfica interativa no Windows 10 e 11 continua pendente. [Ver os resultados da 0.5.2](docs/registros/052/validacao.txt) · [Relate um problema](https://github.com/humbertorochaaa/Logistic_Game/issues/new) com a versão, a unidade, o tipo de veículo e os passos para reproduzir.
