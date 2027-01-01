<p align="center">
  <img src="art/icone.png" width="72" alt="Caixa dourada, símbolo de Logistics Empire">
</p>
<h1 align="center">Logistics Empire</h1>
<p align="center"><strong>Santos &amp; São Vicente</strong><br>Simulação e estratégia em pixel art isométrica na Baixada Santista</p>
<p align="center"><strong>0.5.2 em teste</strong> · Windows 10 e 11 x64 · Português do Brasil · Offline</p>

Você começa com dinheiro em caixa e uma decisão. Vale comprar um galpão no Macuco ou alugar uma unidade na Náutica e investir a diferença em veículos? Monte a equipe, receba os pedidos dos clientes e acompanhe cada caixa da doca até a entrega.

## Jogar no Windows

**[Baixar o jogo portátil](https://github.com/humbertorochaaa/Logistic_Game/releases/download/v0.5.2-teste.1/LogisticsEmpire_0.5.2.exe) · [Baixar o instalador](https://github.com/humbertorochaaa/Logistic_Game/releases/download/v0.5.2-teste.1/LogisticsEmpire_Setup_0.5.2.exe)**

Escolha um dos dois. A opção **Code → Download ZIP** baixa o projeto Godot para desenvolvimento. [Página da versão e somas de verificação](https://github.com/humbertorochaaa/Logistic_Game/releases/tag/v0.5.2-teste.1)

| Opção | Como abrir |
| --- | --- |
| Portátil | Execute `LogisticsEmpire_0.5.2.exe` diretamente. |
| Instalador | Abra `LogisticsEmpire_Setup_0.5.2.exe`. A instalação é por usuário e o atalho é opcional. |

**Confira a versão no menu.** A primeira tela deve mostrar **CARREIRA 0.5.2** e aguardar sua escolha. Selecione **Nova carreira** para começar sem imóveis nem veículos. O galpão já equipado fica em **Outros modos → Turno clássico**.

Os executáveis não têm assinatura digital. Para conferir os arquivos, compare o resultado de `Get-FileHash .\LogisticsEmpire_0.5.2.exe -Algorithm SHA256` no PowerShell com os [valores SHA-256 dos dois executáveis](docs/SHA256SUMS-0.5.2.txt).

## Novidades da 0.5.2

O guia acompanha a operação em 18 etapas. Use **Mostrar onde** para localizar a ação e **Metas** para acompanhar a expansão. Em **Gestão → Partida** você pode reduzir movimentos, ativar o modo Foco e rever avisos. O cadastro aceita logotipo PNG, razão social longa e nove cores. Em **Imóveis**, localize as unidades mapeadas com **Ver no mapa**.

| Carreira | Prévia industrial |
| --- | --- |
| [![Carreira com o guia ativo](docs/previas/atual-1366.png)](docs/previas/atual-1366.png) | [![Placa de operação no pátio](docs/previas/proposta-1366.png)](docs/previas/proposta-1366.png) |

Pressione **F2 no menu inicial** para experimentar a nova HUD com uma carga em andamento. **F2** alterna a interface e **Esc** no pátio retorna ao menu. A demonstração usa uma carreira temporária. [Ver o relatório e as capturas de 720p a 4K](docs/Atualizacao_052.md).

## Sua primeira entrega

<img align="right" src="art/caminhao.png" width="220" alt="Caminhão da Costa Express em pixel art">

1. **Escolha o endereço.** Com R$ 65 mil, alugue o ST-01 no Macuco para reservar capital de giro.
2. **Monte o galpão.** Abra a loja com **L**. Instale prateleira, área de triagem, bancada de conferência, área de expedição e uma doca na última fileira. Deixe a doca em uso misto.
3. **Contrate e compre.** Em **G**, contrate um auxiliar e um motorista. Compre um utilitário e confira a prontidão da unidade.
4. **Receba a carga.** Em **C**, aceite um transporte local. Abra **Recebimentos** e acompanhe o veículo do cliente pela placa **EX**. A equipe descarrega e confere os volumes.
5. **Despache e confira o resultado.** Emita os documentos, espere o veículo próprio carregar e autorize a saída. Acompanhe a rota com **M**. Depois do retorno, abra **Contratos → Concluídos** e clique no saldo para consultar o resultado.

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

Os arquivos ficam em `%APPDATA%\LogisticsEmpire`. A 0.5.2 usa `carreira052.sav` e `manual052.sav`. Se não encontrar essa edição nem o backup, procura 051, 05 e 04 nessa ordem. Mantenha uma cópia antes de atualizar. Para retomar o jogo use **Continuar carreira**. Contratos anteriores à 0.5.1 podem entrar em **Regularização**. [Acessar a versão 0.5.1](https://github.com/humbertorochaaa/Logistic_Game/releases/tag/v0.5.1-teste.1).

## Documentação e desenvolvimento

| Para quem quer… | Onde começar |
| --- | --- |
| Aprender a jogar | [Guia do jogador](docs/jogar.md) · [Economia e riscos](docs/economia.md) |
| Entender a nova logística | [Correções, regras e testes da 0.5.1](docs/Correcao_051.md) · [Registros](docs/registros/051/) |
| Conhecer o cenário | [História](docs/lore.md) · [Mapa e fontes](docs/geografia.md) · [Simulação fiscal](docs/legislacao.md) |
| Explorar os gráficos | [Direção de arte](docs/arte.md) · [Catálogo de animações](docs/animacoes.md) |
| Abrir o código ou gerar os executáveis | [Preparar o Godot 4.8, compilar e testar](docs/desenvolvimento.md) · [Histórico](docs/historico.md) |

O desenvolvimento acontece na branch [teste](https://github.com/humbertorochaaa/Logistic_Game/tree/teste). A [main](https://github.com/humbertorochaaa/Logistic_Game/tree/main) fica reservada para versões aprovadas.

As 22 rotinas passaram em Linux com Godot 4.8. O [teste dos downloads no Windows x64](https://github.com/humbertorochaaa/Logistic_Game/actions/runs/53073837958/job/164347640584) conferiu os dois arquivos publicados, a progressão da carreira e a extração do instalador em modo sem janela. A validação gráfica interativa no Windows 10 e 11 continua pendente. [Ver os resultados da 0.5.2](docs/registros/052/validacao.txt) · [Relate um problema](https://github.com/humbertorochaaa/Logistic_Game/issues/new) com a versão, a unidade, o tipo de veículo e os passos para reproduzir.
