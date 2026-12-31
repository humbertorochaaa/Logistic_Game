# Logistics Empire • atualização corretiva 0.5.1

31 de dezembro de 2026 · Godot 4.8 · Windows x64 · Santos e São Vicente

## Como identificar a versão

O portátil LogisticsEmpire_0.5.1.exe inicia em **CARREIRA 0.5.1** e aguarda sua escolha. No instalador LogisticsEmpire_Setup_0.5.1.exe, use o atalho com a versão 0.5.1. O arquivo instalado se chama LogisticsEmpire.exe e fica em %LOCALAPPDATA%\Programs\LogisticsEmpire-0.5.1. Atalhos anteriores continuam apontando para edições antigas. O terminal já equipado é o modo clássico, acessível em Outros modos.

## Primeira entrega pela nova cadeia

1. Em Nova carreira, funde a empresa com R$ 65 mil e alugue o ST-01 no Macuco. O galpão é entregue vazio.
2. Abra a Loja com L. Instale Prateleira ou Porta-paletes, Área de triagem, Bancada de conferência, Área de expedição e Doca. A doca ocupa duas células na última fileira. Deixe espaço atrás dela. Comece com uso Misto.
3. Em Gestão, contrate auxiliar e motorista. Compre um utilitário. Clique na situação do galpão e resolva os itens pendentes. Para a moto, instale Baia de motos e selecione um malote compatível.
4. Abra Contratos com C e aceite uma entrega local. Consulte Recebimentos, acompanhe a placa EX no mapa e veja a manobra no pátio. Amplie com a roda do mouse. Os volumes só entram no estoque depois da descarga e da conferência.
5. Aguarde triagem, saída do cliente e separação. Emita os documentos. Acompanhe a frota própria encostar e carregar. A lateral do baú fica transparente durante o manuseio. Autorize a saída. O despacho automático pode realizar as duas confirmações quando a simulação permitir.
6. Siga o veículo no mapa com M. Confira o retorno, a conciliação, o resultado da rota e o XP do contrato em Concluídos. Para consultar os recebíveis, clique no saldo.

## O que mudou desde a 0.5.0

| Problema | Correção |
| --- | --- |
| A rua funcionava como doca mesmo sem instalação | Apenas as baias na planta entram no pátio. O acesso, o uso e a compatibilidade são validados. |
| O contrato gerava estoque sem viagem do cliente | O remetente prepara IDs, programa um veículo e percorre o grafo. Cada remessa mantém placa, rota, localização, previsão e manifesto. |
| Um volume podia avançar sem prova do embarque | A posição, o funcionário, a identificação do volume, a conferência, a separação e a ocupação física são verificadas na simulação. |
| O despacho dependia demais dos controles da interface | A saída é validada na autorização e outra vez na manobra. A chegada exige percurso, distância e posição no ponto de entrega. |
| Era difícil entender o que faltava | A tela de prontidão lista 12 requisitos com atalhos. Operação reúne a agenda e as docas. Equipe mostra atribuições. O guia tem 18 etapas. |
| Transferências entre endereços | A filial de destino reserva o recebimento. O veículo manobra, entrega os volumes a um auxiliar e sai da baia. O recibo identifica a baia e a pessoa. |
| Pagamento ou XP sem ciclo completo | O fechamento verifica documentos, quantidades, custódia e recibos. O caixa exige uma liquidação autorizada e única. O XP é concedido no sucesso contratual. |

## Arquitetura e regras de negócio

- **mercado.gd** calcula viabilidade, capacidade, preço, tributação projetada, acesso, pessoal e frota. Cada unidade mantém sua planta, saldo de estoque e reservas. Uma filial equipada não libera a outra.
- **patio.gd** lê as aberturas da planta. O índice espacial identifica cada baia. Clique no uso da baia livre para alternar entre Misto, Recebimento e Expedição. A manutenção e o bloqueio ficam em um controle separado. Uma manobra por vez ocupa o corredor de cada unidade. Cargas podem acontecer em paralelo. A fila prioriza prazo, urgência e retorno.
- **ordem.gd** é a máquina de estados. Um volume sai do manifesto do remetente, passa pelo auxiliar e fica pendente de conferência. Só depois entra no estoque. Na expedição passa do estoque para o funcionário e então para a posição no veículo. A viagem registra uma cópia dos IDs. A entrega retira o volume e gera o recibo antes de voltar. A conciliação exige o fim de todas as viagens.
- **carreira.gd** avança as unidades inclusive fora da câmera. Motorista, auxiliar e operador são alocados por contrato. Conferentes e separadores podem assumir suas tarefas. Um auxiliar pode fazer essas funções na equipe inicial. A agenda e os painéis leem as mesmas ordens.
- **caixa.gd** diferencia venda, recebível e saldo. Combustível e demais custos diretos são reservados e debitados no aceite. Folha, aluguel, provisões e liquidação seguem o calendário existente. O tempo de preparação e de recebimento amplia o prazo operacional no aceite. A estimativa anterior ao aceite pode ser menor.
- **partida.gd** mantém gravação temporária, cópia anterior e validação de identidades, recursos ocupados e progressão. F5 grava o manual e F9 restaura.
- **cenario.gd, atlas.gd e embarque.gd** desenham os estados. O corte lateral, a abertura do baú, a plataforma, a paleteira, a empilhadeira, a posição das caixas e a ação do auxiliar dependem do veículo e da carga. A descarga usa o sentido inverso do manuseio e os pontos de transferência da simulação. A placa EX e a cor da empresa distinguem o cliente. Os 83 PNGs do projeto anterior foram comparados byte a byte e preservados. As novas ações e identificações são compostas em código.

### Exceções por serviço

A coleta e a logística reversa permitem a ida vazia para buscar a carga. A confirmação ocorre após o retorno carregado e a conferência na unidade. A armazenagem exige recebimento, guarda e cumprimento do período. Dispensa veículo próprio, motorista e área de expedição. Uma remessa de transporte comum exige saída carregada. Uma transferência reserva a unidade de destino e mantém os volumes ali até a retirada programada. O pagamento pode ocorrer após o encerramento segundo o prazo comercial.

## Partidas antigas

As gravações ficam em %APPDATA%\LogisticsEmpire. A versão atual usa carreira051.sav e manual051.sav. Se não houver arquivo atual nem sua cópia, a leitura procura a série 05 e depois 04. A série anterior fica intacta. O modo clássico usa arquivos próprios.

Um contrato ativo antigo não contém as provas de entrada da nova cadeia. Na conversão, seus volumes parciais são retirados da operação e os documentos antigos são marcados como substituídos. O contrato volta a Regularização. Após completar a infraestrutura, a carga é reprogramada com novo prazo, sem cobrar o aceite novamente. As viagens parciais desse pedido recomeçam. Os contratos já encerrados mantêm seu histórico.

## Testes realizados

As 20 rotinas abaixo foram executadas no Godot 4.8 em Linux, sem janela. Os arquivos de saída atuais ficam em docs/registros/051 no projeto. Os registros anteriores permanecem para consulta.

| Teste | Resultado observado |
| --- | --- |
| cadeia | Bloqueou falta de estrutura, manutenção, baia incompatível, carregamento fora da doca, auxiliar ausente, mercadoria sem conferência, veículo vazio, carga parcial, motorista ausente, combustível insuficiente, documento ausente, viagem inválida, destino errado, fechamento sem recibo e cobrança duplicada. Confirmou o ciclo regular, a segunda filial vazia e a guarda sem frota. |
| build5 | 7 modelos em transporte e coleta. 6.788 verificações de composição de quadros e 408 recargas. Três carregamentos simultâneos, fila observada, duas unidades e cinco contratos concluídos no cenário de concorrência. |
| modalidades | Todas as 12 modalidades concluídas, incluindo transferência de 27 volumes. |
| guia5, inicio e interface4 | Menu aguarda escolha. Nova carreira inicia sem imóveis, funcionários ou veículos. As 18 etapas e o estado final foram alcançados por ações simuladas. Interface testada em 960×540, 1366×768 e 2560×1440. |
| patio5, manobras e mapa | 25.270 amostras geométricas do pátio, curvas e validação do grafo de 44 nós e 48 trechos. |
| carreira | 12 contratos, 34 recargas e 605 XP. |
| fluxo, controles, ciclo, negocio, persistencia, filiais, revisao, roteiros, continuidade e telas | Regressão de controles, economia, filiais, persistência, continuidade e telas. Todos os processos terminaram sem falha detectada. |
| migracao5, separado das 20 rotinas | O pacote 0.5.0 gravou cinco partidas em carga, fechamento do veículo, viagem, manobra de retorno e conciliação. A 0.5.1 reprogramou e terminou cada caso com 45 XP e uma única liquidação. |

Para reproduzir, importe o projeto no Godot 4.8 e execute, por exemplo, `godot --headless --script tests/cadeia.gd`. Os testes de migração usam os dois pacotes no mesmo perfil de teste. Tanto o projeto quanto o instalador incluem instruções em jogar.md. Consulte o README do código para recompilar.

## Limites conhecidos

- O ambiente de validação não executou o Windows nativo. Ficam pendentes a abertura gráfica em Windows 10 e 11, o atalho, o desempenho de GPU e a avaliação humana das animações. Os executáveis não têm assinatura digital.
- O mapa é uma aproximação regional. Cubatão continua bloqueado. A previsão de chegada cobre a viagem simulada, sem prever a fila do pátio. A espera é representada na fila e no mapa. Não há estacionamento individual desenhado para todos os veículos em espera.
- A agenda é automática. O cliente usa os modelos existentes com identificação e cor próprias. Não há pintura integral exclusiva por empresa. A descarga no cliente final é simulada no mapa, sem cena interna do estabelecimento.
- Os funcionários usam tarefas com trajetórias locais predefinidas. As áreas de trabalho têm posições na planta e o acesso à doca é verificado. Ainda não há navegação individual por todos os obstáculos. Cargos administrativos e de apoio representam funções agregadas.
- O combustível é calculado por distância reservada, sem tanque abastecível. O turno clássico mantém as regras anteriores. Esta atualização afeta a carreira.


## Conferência do pacote exportado

O Godot Linux abriu o pacote incorporado ao executável Windows com --main-pack. A tela inicial registrou CARREIRA 0.5.1 e aguardou escolha. A execução automatizada de --verificar chegou ao resultado de 45 XP. A bateria build5 reproduziu 408 recargas e três carregamentos simultâneos. O teste cadeia usou o arquivo base externo do projeto, pois a exportação omite a pasta de testes. Não foi necessário incluir scripts de teste no jogo.

SHA-256 do jogo portátil e do arquivo que o instalador deve extrair

`fbe5eaf94803d45e8b9d04980fadcf6bfe34314545dbede9a612e16fae02e203`

