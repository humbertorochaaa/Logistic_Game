# Relatório de validação • 0.6.2

## Teste 5 • Instalação da segunda doca e ritmo da carreira

- `tests/armazenagem.gd` instala uma segunda doca durante a descarga em um depósito compacto. Verifica a proteção da passagem da paleteira, a recusa de sobreposição, a cobrança única e o limite da fachada. A partida é salva em movimento e recarregada. O cliente retira a mercadoria pela nova doca.
- `tests/carreira62.gd` cobre as nove combinações de duração e velocidade. O teste de animação verifica o avanço entre quadros, a pausa e a troca de velocidade durante a descarga.

## Teste 4 • Contratos simultâneos, relógio e animações

- O cenário de contratos simultâneos em `tests/armazenagem.gd` aceita a segunda proposta durante a descarga da primeira, com um auxiliar, uma paleteira e duas vagas. Confere a lotação, o bloqueio sem cobrança, a recarga, a fila da doca, a guarda simultânea, a liberação de espaço e os dois encerramentos.
- `tests/carreira62.gd` confere as três durações do dia em cada velocidade e o fluxo completo até o pagamento.
- `tests/armazenagem.gd` testa os atalhos, a manobra do veículo e a paleteira numa descarga real. Verifica se a imagem avança entre dois passos, se a pausa conserva essa posição e se trocar de velocidade mantém a sequência sem registrar estoque antes do depósito.

## Teste 3 • Godot 4.8 em Linux

- `tests/armazenagem.gd` cobre reserva no aceite, colisão, corredor, coleta com garfos, impedimento de venda e conversão, recarga durante a movimentação e retirada em nível elevado. Com uma CH e um porta-paletes, sete posições físicas oferecem três posições operacionais no piso. A empilhadeira com operador libera as quatro elevadas. Inclui testes da pausa e das teclas de velocidade.
- `tests/lotes.gd` exercita 21 volumes divididos em dois paletes nos fluxos de guarda, transferência com retirada local, coleta e frete. A semente fixa na entrega isola os sinistros aleatórios.
- O ensaio econômico de 35 dias com capital inicial de R$ 10.500 concluiu oito contratos, nível 7, dívida zero. O saldo ao fim do período foi R$ 8.392.
- As simulações usam salvamentos de teste. O fluxo de prévia valida as capturas e os pacotes Windows antes da publicação.

## Histórico do teste 2

Godot 4.8 stable em Windows, perfil isolado, com malha de reserva. O editor gráfico registrou OpenGL em uma RTX 3070. A base binária completa do atlas está na branch remota. A verificação com essa base é uma etapa separada da compilação.

O ensaio gráfico da segunda prévia recriou o BS-22 sem computador, após sete avanços e recarga de um salvamento de teste. A lista indicou a estação ausente. A instalação descontou R$ 600. O filtro **Só armazenagem** levou a uma diária com oito recibos, retirada pelo cliente e 44 XP no encerramento. Uma segunda empresa passou do aluguel ao aceite pelos controles do tutorial. Nenhum salvamento pessoal foi usado.

| Cenário | Evidência local |
| --- | --- |
| Fundação no menor capital, bloqueios, estoque, documentos, retirada e fechamento único | R$ 10.500 iniciais. Depois do aluguel e montagem, R$ 5.364. Após o primeiro fechamento, R$ 5.984 e 44 XP. |
| Carreira sem frota por 35 dias simulados | 9 contratos, 0 falhas, nível 7, R$ 9.490 e dívida zero. A composição das ofertas e a distância mudam com a malha. |
| Expansão e rotação | Bloqueio em obra, quatro novas células, instalação no anexo, colisão recusada, rotação e expansão recuperadas do save. A conexão da esteira mudou ao girar e voltou ao restaurar a orientação. |
| Distribuição automatizada | O contrato foi bloqueado sem esteira. Após a conexão, dois comprovantes em posições diferentes, fiscais e financeiros associados a computadores, veículo de volta e XP somente no fechamento. |
| Risco e seguro | Cotação básica de R$ 680 para R$ 1.053 após perda sem cobertura. Com apólice, perda de R$ 20 mil resultou em R$ 18 mil de indenização e R$ 2 mil de franquia. Limite esgotado, duplicidade, aceites antigos, vigência e recuperação do preço exercitados. |
| Migração | Save criado com o código da 0.6.1 em Guarda. O contrato CT-00002 manteve R$ 405.140 e os mesmos sete identificadores. A conciliação concedeu 44 XP. Novo save recarregado. |
| Interface | Cena real em janela de 1536 × 864 com ações de aluguel, aceite, emissão, consulta de XP, seguro, extrato, guia, obra e noite. Capturas geradas pelo viewport do Godot. |
| Regressões | Suítes modalidades, rede60, cadeia, turno53 e operacao54 com zero falhas. O verificador do jogo chegou à cena Progressao com XP. |

## Reprodução

Execute o Godot na raiz do projeto, com diretório de usuário de teste. O arquivo de origem da migração é criado por `tests/origem62.gd` **na cópia da 0.6.1**. O teste `legado62` o abre na 0.6.2. A sequência exata, incluindo os hashes do editor e dos modelos de exportação, está no [fluxo de empacotamento](../.github/workflows/previa-062.yml).

```sh
godot --headless --import
godot --headless --script tests/carreira62.gd
godot --headless --script tests/economia62.gd
godot --windowed --audio-driver Dummy --script tests/capturas62.gd
godot --windowed --audio-driver Dummy --script tests/primeira62.gd
godot --headless -- --verificar
```

Os cenários históricos usam `iniciar_base` para reproduzir o capital e as permissões das versões anteriores. O arranjo de máquinas da suíte modalidades foi reposicionado para preservar o corredor entre triagem e expedição. Os testes de carreira e economia iniciam pela regra nova. Os testes isolados de expansão, seguro e B2C ajustam o nível em memória para exercitar recursos avançados. A simulação econômica e a sequência de capturas evoluem por contratos.

O teste temporal verifica a conversão de 1×, 5× e 10×. A simulação acelera por passos, sem cronometrar duas horas reais. A cobertura é parcial. Os ensaios automáticos não certificam cada detalhe de animação, toda a malha geográfica ou o equilíbrio financeiro de uma grande empresa.

## Pacotes e resultados remotos

[Execuções da prévia](https://github.com/humbertorochaaa/Logistic_Game/actions/workflows/previa-062.yml) · [Arquivos publicados após validação](https://github.com/humbertorochaaa/Logistic_Game/releases/tag/v0.6.2-teste.2)

O fluxo exige atlas offline, teste de migração, cenários de carreira e regressão, exportação x64, verificação dos dois pacotes e execução no Windows em modo sem janela. Uma falha impede a publicação. Os arquivos de teste não têm assinatura digital. As somas SHA-256 ficam junto dos downloads.
