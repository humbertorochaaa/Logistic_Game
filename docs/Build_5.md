> **0.5.1** · Consulte [fluxo, animações, requisitos e testes atuais](Correcao_051.md). Os registros abaixo descrevem versões anteriores.

# Logistics Empire • Santos & São Vicente
## Build 5 • Carreira 0.5.0 • 31 de dezembro de 2026

A primeira tela precisa exibir **CARREIRA 0.5.0** e esperar a escolha do jogador. Nova carreira leva à fundação da empresa. A confirmação abre o mapa. O galpão equipado permanece disponível no turno clássico, dentro de Outros modos. Os recursos abaixo pertencem ao modo Carreira.

### Entregas e correções

| Relato ou problema observado | Mudança na 0.5.0 | Verificação |
| --- | --- | --- |
| Dificuldade para distinguir o arquivo novo do antigo | Versão no menu e título da janela, recurso Windows 0.5.0.0 e pasta de instalação própria | Abertura do pacote e identificação do PE |
| Manobra ancorada em uma coordenada fixa | Eixo calculado pela planta, curva até a avenida, frenagem ao chegar, espera e marcha a ré | 25.270 posições com verificação de contorno |
| Uma operação bloqueava a unidade inteira | Contratos independentes, fila ordenada, motorista e veículo exclusivos, reserva de equipamento e corredor de manobra | Três cargas simultâneas, uma espera e uma segunda unidade ativa |
| A moto repetia a lógica de caminhão | Baú articulado, acesso próprio, malotes e limite de um volume | Transporte, coleta e recusa de carga incompatível |
| O interior não explicava o que estava sendo embarcado | O manifesto determina a ocupação. A mão ou a máquina detém o identificador em trânsito. O fechamento restaura a carroceria. | Sete modelos em dois sentidos e retomada em manuseio |
| O valor do contrato podia ser confundido com saldo | Notificação, extrato, gráficos, provisões, histórico por viagem e contratos associados | Pagamento a prazo, virada mensal e comparação do saldo |
| O começo da carreira dependia de instruções externas | Guia de 15 etapas, objetivos, atalhos, indicação do próximo botão e explicação dos bloqueios | Teste por cliques com capital mínimo e retomada |
| Risco de regravar um save da Build 4 | Novos arquivos 05 e leitura de compatibilidade dos arquivos 04 | Cinco pontos de restauração criados com a versão anterior |

### Como reproduzir o primeiro frete

1. Abra LogisticsEmpire.exe, escolha Nova carreira, mantenha o guia ligado, selecione Santos e R$ 65.000.
2. Clique em Criar empresa, aproxime o mapa e compare imóveis. Alugue o ST-01, Macuco.
3. Com L, coloque uma prateleira em área livre e uma doca na última linha junto à rua. Deixe a linha anterior desimpedida.
4. Contrate um auxiliar e um motorista. Compre um utilitário e consulte as ofertas da ViaMar Express. No cenário inicial de teste, a referência é CT-00011.
5. Aceite o contrato e aguarde a triagem. Clique em Emitir documentos e observe a carga. Autorize a saída. Use M para acompanhar o trajeto e o retorno.
6. Abra a notificação e confira o extrato no saldo em caixa. Veja Contratos, Concluídos e Fiscal. Compare os imóveis novamente para planejar a expansão.

### Regras e escopo

A posição e os dados dos imóveis vêm da base da Build 4. O desenho do entorno é uma interpretação regional. Só o cenário de Macuco usa o fundo portuário. A vista regional continua mostrando a costa. A carreira mantém os clientes, a progressão, a reputação, os regimes simulados e os ciclos contratuais. O XP continua condicionado ao fechamento bem-sucedido de cada ciclo. O cálculo da multa e das bonificações segue a versão anterior.

### Limitações conhecidas e trabalho pendente

- O ambiente de validação executa Godot 4.8 em Linux, sem janela. Falta abrir os dois executáveis nativamente em Windows 10 e 11 x64, confirmar o atalho, testar o desempenho e inspecionar os pixels e o texto com as fontes do Windows. Os binários não possuem assinatura digital.
- A avaliação de usabilidade com uma pessoa sem experiência no jogo permanece pendente. Os testes de interação automatizados verificam o fluxo e o alcance dos controles.
- O galpão tem uma fachada modular fixa, até três docas e um corredor compartilhado. A fila é um estado lógico exibido em Docas e fila. Os veículos que esperam fora do pátio não têm sprites de estacionamento. A manutenção é uma interdição manual.
- A equipe usa pontos de operação e trechos de aproximação predefinidos. A validação considera a borda, a ligação ao grafo, ocupação e o corredor imediato. A movimentação entre todos os móveis ainda não tem busca de caminhos individual ou física contínua de colisões.
- As animações detalhadas representam a carga na origem e o descarregamento local de coletas. Entregas no cliente e transferências ao destino são registradas na simulação e no mapa, sem cena individual de descarga no estabelecimento remoto. As prateleiras resumem o estoque com um limite visual. A contagem oficial está na operação.
- Os veículos mantêm os modelos aprovados. Parte da frota compartilha geometria básica. A quantidade, o mecanismo, o ritmo e a forma de acesso diferenciam os trabalhos. A paleteira ou empilhadeira depende da disponibilidade. A distribuição usa slots e lado alternado, sem cálculo dinâmico de carga por eixo.
- A contratação vincula profissionais por unidade. A escala do motorista e a seleção dos volumes do contrato são automáticas. O combustível é debitado por viagem prevista no aceite. Ainda não há tanque individual, posto ou alerta de tanque vazio na carreira.
- Para a série 04, só é possível mostrar referências financeiras guardadas no arquivo antigo. Custos fixos compartilhados aparecem no consolidado. A rentabilidade por unidade, placa ou contrato usa margem direta. Os indicadores de produtividade se limitam a volumes e serviços em andamento ou encerrados.
- Cubatão permanece bloqueado até a validação da malha. Todas as informações fiscais são simulações de jogo.

Veja também jogar.md, testes.md, tecnica.md, animacoes.md, economia.md, geografia.md, lore.md, arte.md e historico.md.
