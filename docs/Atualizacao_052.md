# Logistics Empire 0.5.2 · Do primeiro imóvel à primeira entrega

A partida de carreira começa na escolha da empresa. O jogador pode usar a orientação, recolhê-la ou jogar por conta própria. A proposta de interface industrial está em uma demonstração separada, acessível por **F2 no menu inicial**.

[Baixar a prévia para Windows](https://github.com/humbertorochaaa/Logistic_Game/releases/tag/v0.5.2-teste.1) · [Guia do jogador](jogar.md) · [Comparar o código com a 0.5.1](https://github.com/humbertorochaaa/Logistic_Game/compare/v0.5.1-teste.1...v0.5.2-teste.1)

## O que atrapalhava a primeira partida

O cadastro tratava a razão social como um nome curto. A localização de um imóvel dependia de reconhecer o bairro no mapa. A introdução e as dicas não mostravam com clareza qual decisão resolveria o próximo bloqueio. O mesmo peso visual em vários botões fazia Gestão competir com a autorização da viagem. Consultar uma dica e realizar uma compra também precisavam ter consequências claramente diferentes.

O jogo usa Godot 4.8 e GDScript. A simulação de empresa, contratos, pátio e caixa controla os fatos. O guia lê o estado das unidades, a fase da carga e as consultas já feitas. Não há recompensa por clicar em uma aula nem alterações no relógio, nos tributos ou nos preços para acelerar o aprendizado. Os sprites e sete modelos de veículos foram mantidos.

## Primeira carreira

1. Escolha **Nova carreira**. Defina a razão social, o nome fantasia, o responsável, a identificação fictícia, o capital e a cidade. Confira a marca antes de confirmar.
2. O mapa apresenta a empresa e o caixa. Compare compra e aluguel. Use **Ver no mapa** para localizar uma ficha e retornar à mesma seleção.
3. O imóvel chega vazio. A Loja sugere uma posição válida para o item escolhido. A compra ocorre ao posicioná-lo. Monte a estrutura, forme a equipe e escolha o veículo na ordem que preferir.
4. Compare as propostas e os motivos de bloqueio. Aceite um transporte local, acompanhe o recebimento, emita os documentos e autorize a saída. O guia muda conforme a carga avança. A segunda linha explica o motivo da ação.
5. Confira o resultado, os valores a receber, a experiência e a provisão fiscal. Decida onde reinvestir.

| Cadastro | Boas-vindas | Imóvel | Localização |
| --- | --- | --- | --- |
| [![Identidade](previas/empresa.png)](previas/empresa.png) | [![Premissa](previas/inicio.png)](previas/inicio.png) | [![Ficha](previas/imoveis.png)](previas/imoveis.png) | [![Mapa](previas/mapa.png)](previas/mapa.png) |

[Galpão vazio](previas/vazio.png) · [Loja](previas/loja.png) · [Marcos](previas/marcos.png)

## Personalização e acessibilidade

- A razão social aceita colagem, acentos e pontuação. Espaços sozinhos impedem a confirmação. O perfil guarda o texto integral e a área compacta usa reticências. **Ver completo** abre a consulta. Os demais campos curtos mantêm o limite anterior.
- O cadastro aceita PNG de até 16 MiB, 16 megapixels e 8.192 pixels por lado. Valida extensão, assinatura, dimensões, decodificação e transparência total. O jogo guarda no perfil uma cópia proporcional com até 384 pixels no lado maior. Remover o arquivo de origem não apaga a marca. Preto, cinza e branco ampliam a paleta para nove cores. O texto sobre as cores do jogo escolhe tinta clara ou escura. A legibilidade da arte importada depende do arquivo.
- O guia oferece 18 etapas, revisão, pulo, retomada e recolhimento. O destaque aparece no controle disponível. **Mostrar onde** orienta sem contratar ou aceitar uma oferta. Botões desativados têm dicas ao passar o mouse.
- O modo Foco reduz atalhos e notificações no galpão. Movimento reduzido corta deslocamentos automáticos de câmera e animações de ambiente, mantendo as operações visíveis. Os avisos recentes ficam em destaque por até 8,5 segundos. O histórico guarda até 60 registros.
- Oito marcos opcionais registram primeiro galpão, primeira entrega de transporte, primeiro contrato positivo, dois veículos, segunda unidade, dez contratos, R$ 100 mil faturados e três unidades. O marco conquistado permanece no histórico mesmo se a frota diminuir. O progresso não gera XP extra.

## Diagnóstico dos nove componentes

| Elemento | Visibilidade, prioridade e decisão |
| --- | --- |
| Empresa | Permanente, discreta. A marca e o nome fantasia identificam a partida. Clique para consultar o perfil e o nome completo. |
| Propriedade | Permanente após a aquisição. Antes dela, o espaço chama para a escolha. Código e bairro identificam quem recebe compras e equipe. |
| Caixa | Permanente, alta prioridade. O saldo disponível abre o Financeiro. Recebíveis e lucro ficam no detalhe. |
| Relógio | Permanente. Hora, pausa e velocidade formam um grupo. A seleção indica o ritmo atual. |
| Doca | Contextual e prioritária durante a transferência. A fase acompanha volumes recebidos, a bordo ou entregues. No protótipo a placa identifica também o contrato e o prazo. |
| Mensagens | Temporárias, consultáveis. O aviso de marco pode sumir sem perder o registro. Um bloqueio tem precedência na orientação. |
| Barra de ações | Mostra comandos do pátio. Foco recolhe atalhos. A placa experimental combina estado, motivo e próxima ação para liberar espaço na cena. |
| Câmera | Controles pequenos junto às ações do galpão. Roda, Home e aproximação da baia evitam abrir menus. |
| Gestão | Acesso secundário com G. A cor de destaque identifica a ação operacional relevante, como emitir documentos ou autorizar a saída. |

**O que significam 0:14 e 19 / 24?** No turno clássico, [operacao.gd](../src/operacao.gd) desconta o passo de simulação de `prazo` e verifica a pontualidade para o bônus do lote. A leitura 0:14 indica 14 segundos restantes. [painel.gd](../src/painel.gd) compara `frota.carga.size()` com `frota.capacidade()`. São 19 volumes no veículo para 24 vagas. Agora aparecem os rótulos **Prazo** e **Carga**. Na carreira, a capacidade varia por modelo. Entrega confirmada, entrada no galpão e carga a bordo são medidas distintas.

## Comparação da HUD no mesmo instante

O contrato CT-00011 está carregando um utilitário com três volumes a bordo. As imagens usam a mesma câmera e o mesmo estado da simulação. A vista atual já inclui as correções de orientação da 0.5.2.

### Carreira atual

![HUD da carreira](previas/atual-1366.png)

### Proposta industrial

![Placas do pátio](previas/proposta-1366.png)

No menu inicial, pressione **F2** para abrir [Patio.tscn](../prototipo/Patio.tscn). Alterne com **F2** durante a operação. Use **Esc** no pátio para sair. Essa sessão temporária usa a simulação do jogo e reutiliza os menus internos. A proposta ainda não substitui a interface da carreira.

| Resolução | Atual | Proposta |
| --- | --- | --- |
| 1280 × 720 | [Carreira](previas/atual-1280.png) | [Industrial](previas/proposta-1280.png) |
| 1366 × 768 | [Carreira](previas/atual-1366.png) | [Industrial](previas/proposta-1366.png) |
| 1920 × 1080 | [Carreira](previas/atual-1920.png) | [Industrial](previas/proposta-1920.png) |
| 2560 × 1440 | [Carreira](previas/atual-2560.png) | [Industrial](previas/proposta-2560.png) |
| 3840 × 2160 | [Carreira](previas/atual-3840.png) | [Industrial](previas/proposta-3840.png) |

## Sistema visual proposto

- Placas chanfradas em aço azul `#173448` com borda e sombra rígida `#071D2A`. Usar uma placa por grupo funcional e deixar o centro livre. O amarelo `#FFC04E` marca a próxima ação e o ritmo selecionado. Menta `#60E8BB` indica progresso. Marfim `#FFF9E8` e cinza claro `#B0C9CF` distinguem dados e contexto.
- O letreiro PÁTIO foi desenhado em grade. Textos corridos, valores e prazos usam a fonte legível da carreira, com 13 a 21 unidades lógicas. Ícones de 8 × 8 acompanham rótulos. Parafusos, recortes e faixas substituem decoração difusa.
- Clarear a superfície sob o ponteiro, realçar a seleção e reservar contornos de orientação para o destino. Explicar indisponibilidade com texto. Usar animação breve de câmera e desativá-la com Movimento reduzido.
- Antes de estender a proposta a outras telas, medir a leitura do prazo e a descoberta da ação. Em seguida, trabalhar a fila de docas, os documentos de transporte e os relatórios financeiros, um conjunto por vez.

## Validação executada

O Godot 4.8 concluiu 22 rotinas no Linux sem falhas reportadas, incluindo guia, abertura, simulação, economia, persistência, contratos, movimentação e interface. A rotina de veículos registrou 6.788 quadros de simulação e 408 recargas. A do pátio avaliou 25.270 amostras. A validação do guia percorreu os índices 0 a 18, com 45 XP ao final.

O pacote do portátil abriu no menu e iniciou uma empresa com zero imóveis, veículos e funcionários. O teste de experiência no pacote realizou 51 verificações, incluindo razão social longa, PNG opaco e transparente, arquivo inválido, substituição, remoção, restauração sem o original, cores, ordem livre, tutorial desligado, retomada e demonstração. A rotina levou 4,753 s e o pico de memória estática informado pelo Godot foi de aproximadamente 213 MiB. É uma amostra de teste sem janela e não mede FPS, VRAM nem memória total do jogo no Windows.

Uma partida gerada pela 0.5.1 durante o carregamento de duas caixas foi retomada no pacote 0.5.2. A conclusão rendeu 45 XP e uma liquidação. O arquivo de origem permaneceu intacto. O teste não cobre todas as partidas antigas possíveis.

A [execução gráfica](https://github.com/humbertorochaaa/Logistic_Game/actions/runs/53073169153) gerou 17 capturas em Linux com Xvfb, incluindo as duas HUDs nas cinco resoluções. Foram revisados o enquadramento, os botões, o cadastro e o texto da operação mostrada. O teste de interação também conferiu os centros clicáveis. Falta testar escala de exibição do Windows e combinações extremas de texto em todos os menus.

O [teste dos downloads no Windows x64](https://github.com/humbertorochaaa/Logistic_Game/actions/runs/53073837958/job/164347640584) baixou o portátil e o instalador da prévia, conferiu os dois SHA-256 e executou ambos em modo sem janela. O jogo chegou ao resultado de 45 XP. O instalador extraiu 15 arquivos duas vezes e confirmou o mesmo SHA-256 do portátil. A criação do atalho e a instalação interativa em um PC pessoal ainda precisam de validação. [Registros das rotinas locais](registros/052/validacao.txt).

## Arquivos e responsabilidades

| Área | Arquivos |
| --- | --- |
| Regras de orientação e eventos | `src/rota52.gd`, `src/guia5.gd`, `src/empresa.gd`, `src/central.gd` |
| Cadastro, avisos, HUD e mapa | `src/diretoria.gd`, `src/painel.gd`, `src/atlas.gd`, `src/cenario.gd` |
| Entrada, controle e gravação | `src/inicio.gd`, `src/jogo.gd`, `src/partida.gd` |
| Protótipo novo | `prototipo/Patio.tscn`, `prototipo/patio52.gd`, `prototipo/placa.gd` |
| Testes | `tests/inicio.gd`, `tests/experiencia52.gd`, `tests/compatibilidade52.gd`, `tests/capturas52.gd` |
| Versão e distribuição | `project.godot`, `export_presets.cfg`, `gerar.ps1`, `tools/Marca.cs`, `setup/`, `.github/workflows/` |
| Documentação | `README.md`, `docs/jogar.md`, `docs/desenvolvimento.md`, este relatório e `docs/previas/` |

## Pendências e próximos testes

Cinco imóveis têm um nó utilizável no mapa atual. A localização centraliza esse ponto, sem inventar coordenadas para as demais fichas. A base regional é aproximada. Priorizar a validação dos endereços restantes. Avaliar a troca da marca depois de fundar a empresa, a navegação integral por teclado e a leitura dos menus em monitores com escala de 125% e 150%.

Em um teste com novos jogadores, observar se entendem o papel em 30 segundos, identificam o primeiro objetivo em um minuto, agem sem ajuda em três, explicam o fluxo em cinco e visualizam a expansão em dez. Registrar onde hesitaram, qual ação escolheram e se encontraram o histórico sem ajuda. Esses tempos são metas futuras. Ainda não houve playtest com iniciantes.

### Oportunidades que dependem de novas mecânicas

Metas de participação de mercado exigiriam dados de concorrentes. Expansão para regiões adicionais depende de mapas e rotas validados. Só introduzir essas metas quando houver dados reais da simulação para medi-las.
