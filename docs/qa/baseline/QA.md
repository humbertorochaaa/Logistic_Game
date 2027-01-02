# QA inicial — 0.6.2-teste.5
**INCONCLUSIVO para promoção à main.** Commit do jogo: `21fbdb4dae27e433f66b8decaaa0a05d0b750ad5`. Inspeção em 02/01/2027.
## Evidências e ambiente
- [CI de origem 53295157735](https://github.com/humbertorochaaa/Logistic_Game/actions/runs/53295157735): 14 suítes passaram, Linux Godot 4.8 stable; dois executáveis nativos Windows Server 2025 x64 **headless** aprovados (progressão 44 XP, atlas offline, instalador/dupla extração). Artefato Windows-062 ID 18464453411, SHA-256 do ZIP `20f208c1336b715b590d9c6ef0cbebfb2466537765d6ac819035f8c900fcf525`. Esta é evidência histórica, não execução Windows desta sessão.
- [Release já existente](https://github.com/humbertorochaaa/Logistic_Game/releases/tag/v0.6.2-teste.5), portátil e instalador x64. Nenhuma release nova autorizada.
- Execução independente Linux Godot `4.8.stable.official.6b1d9928d`, perfil XDG descartável, sem Xvfb ou Wine, resolução lógica do projeto 1536×864; sem medição real de FPS/CPU/RSS.
- Logs locais em [logs/](logs/), sem saves pessoais.
## Casos reexecutados
| Caso | Resultado | Evidência |
|---|---|---|
| Importação Godot | PASS, exit 0 | importação local (cache, sem GUI) |
| início | PASS | [log](logs/inicio.log) |
| armazenagem | PASS | [log](logs/armazenagem.log) |
| lotes | PASS | [log](logs/lotes.log) |
| carreira62 | PASS | [log](logs/carreira62.log) |
| economia62 | PASS | [log](logs/economia62.log) |
| atlas61 | PASS | [log](logs/atlas61.log) |
| modalidades | PASS | [log](logs/modalidades.log) |
| rede60 | PASS | [log](logs/rede60.log) |
| cadeia | PASS | [log](logs/cadeia.log) |
| turno53 | PASS | [log](logs/turno53.log) |
| operacao54 | PASS | [log](logs/operacao54.log) |
| migração real 0.6.1→0.6.2 | PASS | [origem](logs/origem62.log), [destino](logs/legado62.log) |
| recuperação de backup (novo teste) | PASS | [log](logs/qa_backup.log) |
| probe truncado (isolado) | PASS, 13 checks | [log](logs/qa_backup_probe.log) |
| resistência (novo teste) | PASS, 3 ciclos / 6 contratos / ~6,8s | [log](logs/qa_resistencia.log) |
Os probes exercitam o código original desta build com novos scripts externos de teste; não representam uma nova build de distribuição.
## Regressão e desempenho
CI anterior [teste.4](https://github.com/humbertorochaaa/Logistic_Game/actions/runs/53235429133) também passou 14 suítes e Windows headless. Economia 35 dias: R$ 5.199→8.551, 8 contratos, nível 7, 0 falhas e 0 dívida (idêntico na teste.4 e na execução local). Atlas histórico 64→67 ms; rede 1.062→1.109 ms, local 119 ms/2.039 ms (ambientes diferentes; não concluir regressão). Probe resistência: memória estática Godot 81.962.946 bytes, não RSS. 
## Achados rastreáveis
- QA-001 (baixa, observação de robustez): save de 1 byte emite `ERROR: Condition "len < 4"` em `src/partida.gd:68` antes de recuperar o backup. Reproduzido no probe: gravar duas vezes; truncar apenas o arquivo sintético; carregar; esperado recuperar backup (funcionou); observado log de decodificação. Não houve perda de dados no caso. Recomendar validação de comprimento antes de decodificar; teste de regressão deve rejeitar arquivos inválidos sem crash, recuperar backup válido e retornar null se ambos inválidos. Nenhuma correção aplicada.
- QA-DOC-001: seção Reprodução em docs/Testes_062.md ainda descrevia 1/2/4×, enquanto código/testes atuais e README usam 1/5/10×. Divergência documental, não bug de jogo.
Nenhuma falha crítica/alta comprovada nesta rodada. Pendências: GUI Windows interativa, instalação manual, input físico, resoluções/FPS/RSS, stress progressivo multi-filiais/veículos, 50 níveis, faltas/turnos prolongados. Não simulamos aprovação.
