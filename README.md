<p align="center">
  <img src="art/icone.png" width="72" alt="Caixa dourada, símbolo de Logistics Empire">
</p>
<h1 align="center">Logistics Empire</h1>
<p align="center"><strong>Baixada Santista</strong><br>Simulação e estratégia em pixel art isométrica na Baixada Santista</p>
<p align="center"><strong>0.6.2 • Teste 5</strong> · Windows 10 e 11 x64 · Português do Brasil · Offline</p>

Comece alugando um depósito compacto, sem veículos próprios. Receba mercadorias, organize a armazenagem e devolva a carga ao cliente. O XP vem da conclusão dos contratos. A partir do nível 6, amplie o galpão e prepare sua primeira operação de transporte.

Na **Loja (L)**, instale doca, triagem, área no chão, expedição e paleteira manual. Contrate um auxiliar. Em **Só armazenagem**, o veículo é do cliente. Você pode aceitar vários contratos enquanto houver vagas compatíveis. Uma única equipe atende os veículos em fila. Abra **Operação → Armazenagem** para conferir as vagas e remanejar paletes durante a guarda. As teclas **1, 5 e 0** selecionam **1×, 5× e 10×**. Na configuração padrão, o dia leva 75 minutos em 1×, 15 minutos em 5× e 7 minutos e 30 segundos em 10×. Espaço pausa e F6 avança até a próxima decisão ou um dia.

O depósito compacto aceita duas docas. Você pode instalar a segunda durante um contrato. Em **Loja → Doca**, escolha duas células livres junto à rua, com acesso por trás e fora da rota dos equipamentos.

## Baixar para Windows 10 e 11 • 64 bits

**[Instalador 0.6.2](https://github.com/humbertorochaaa/Logistic_Game/releases/download/v0.6.2-teste.5/LogisticsEmpire_Setup_0.6.2.exe)** · **[Portátil 0.6.2](https://github.com/humbertorochaaa/Logistic_Game/releases/download/v0.6.2-teste.5/LogisticsEmpire_0.6.2.exe)**

Escolha um arquivo. O instalador inclui o jogo e o manual. O portátil abre direto. Confira **CARREIRA 0.6.2 • TESTE 5** no menu inicial. O instalador usa uma pasta própria. Para retomar sua partida, use **Continuar carreira** ou **Carregar manual**. Os executáveis são de teste e não têm assinatura digital.

Se preferir, abra a [página da versão 0.6.2](https://github.com/humbertorochaaa/Logistic_Game/releases/tag/v0.6.2-teste.5) e expanda **Assets**. A opção **Code → Download ZIP** baixa o projeto para desenvolvimento.

## Carreira 0.6.2 • branch teste

[Carreira 0.6.2 e limitações](docs/Carreira_062.md) · [Testes e regressões](docs/Testes_062.md) · [Atlas da 0.6.1, controles e fontes](docs/Fontes_061.md) · [Guia de expedição da 0.6.0](docs/Atualizacao_060.md) · [Compilar para Windows](docs/desenvolvimento.md) · [Hashes dos downloads](https://github.com/humbertorochaaa/Logistic_Game/releases/download/v0.6.2-teste.5/SHA256SUMS-0.6.2.txt)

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

## Primeiro contrato • Só armazenagem

**O cliente entrega e retira a carga. Você não precisa de veículo nem motorista.** O cartão no galpão mostra a próxima ação. Pressione **F1** para abrir o tutorial. Se não aparecer nenhuma oferta em Disponíveis, confira a lista de requisitos. A diretoria pode emitir os documentos da guarda manualmente.

![Filtro Só armazenagem e condições do contrato](https://github.com/humbertorochaaa/Logistic_Game/releases/download/v0.6.2-teste.5/cena-17-so-armazenagem.png)

1. Em **Imóveis**, alugue o depósito compacto. Não é preciso comprar um caminhão.
2. Na **Loja**, instale doca, triagem, área no chão, expedição e paleteira manual. Deixe a doca na borda da rua.
3. Em **Equipe**, contrate um auxiliar. Abra **Contratos → Disponíveis → Só armazenagem**, escolha uma proposta de 1 dia e clique em **Aceitar**.
4. Aguarde a conferência e solicite os documentos. Use **F6** para adiantar o tempo até a próxima decisão. O cliente retorna após o período de guarda.
5. Abra **Empresa** para ver o progresso e clique no caixa para comparar faturamento e recebimentos. Em **Tutorial (F1)**, consulte as próximas etapas, horários e duração do dia.

| Recebimento | Galpão ampliado |
| --- | --- |
| ![Recebimento](https://github.com/humbertorochaaa/Logistic_Game/releases/download/v0.6.2-teste.5/cena-03-recebimento.png) | ![Ampliação](https://github.com/humbertorochaaa/Logistic_Game/releases/download/v0.6.2-teste.5/cena-11-ampliacao.png) |

## Controles

| Tecla | Ação | Tecla | Ação |
| --- | --- | --- | --- |
| **Q / E / R** | Girar na loja | **F6** | Avançar até uma decisão ou um dia |
| **L** | Loja | **G** | Gestão |
| **C** | Contratos | **M** | Mapa |
| **Tab** / **Shift + Tab** | Alternar unidades | **Home** | Centralizar a câmera |
| **Roda do mouse** | Zoom | **WASD** | Mover a câmera |
| **Espaço** | Pausar | **1**, **5**, **0** | 1×, 5×, 10× |
| **F5** / **F9** | Salvar e carregar | **F11** | Tela cheia |

## Partidas salvas

O jogo grava `carreira062.sav` e `manual062.sav` em `%APPDATA%\LogisticsEmpire`. A migração busca as versões anteriores sem gravar sobre os arquivos da 0.6.1. O XP é preservado e o nível é recalculado. [Backup do projeto 0.6.1](https://github.com/humbertorochaaa/Logistic_Game/archive/a222fd7cce1bdb5ca4f5d3f36e0cd3c4d2a184be.zip).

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

## Qualidade e evolução

[Agentes QA e análise sênior, CI e instruções de execução](docs/qa/README.md). A branch teste gera artefatos e relatórios; a publicação e promoção exigem decisão humana.
