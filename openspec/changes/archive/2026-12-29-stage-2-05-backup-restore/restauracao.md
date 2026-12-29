# Relatório de recuperação em ambiente isolado

[Fixture prevista](oraculo.md) · [Contrato](manifesto.md)

## Procedimento

Usar somente Firestore Emulator em 127.0.0.1 na porta 18585. O código exige EmulatorOnly e nomes de projeto demo. Com TEST_BACKUP=1 e FIRESTORE_EMULATOR_HOST=127.0.0.1:18585, executar no repositório API

```powershell
dotnet test tests/CompreiNoTopo.Tests -c Release --no-restore -m:1 -p:UseSharedCompilation=false --filter "FullyQualifiedName~PortfolioBackupTests|FullyQualifiedName~ResetHttpRecovery"
```

PortfolioBackupTests cria a origem, reconcilia, interrompe pelo gancho AfterBackupPart e abre outro repositório. PortfolioOperationTests.ResetHttpRecovery exercita o host HTTP .NET com tokens sintéticos. As três massas e o caso HTTP passaram na mesma execução em 11 s. A duração não representa latência de produção.

| Caso | Resultado observado |
| --- | --- |
| 401 e 850 compras | Progresso de 400 transações, todos os originais presentes. Retomada concluiu sem repetir exclusões |
| Titular trocado, revisão divergente, prazo no passado | Conflito e mesmas contagens originais |
| Parte ausente ou checksum adulterado | Publicação recusada. Após reparo da fixture a mesma base pôde ser confirmada |
| 5.001 compras e contagem 5.000 | Conflito, 5.001 documentos presentes, alerta e tema preservados. O cenário encerra na rejeição |
| 401 restauradas | 401 unidades, R$ 4.010 investidos |
| 850 restauradas | 850 unidades, R$ 8.500 investidos |
| Dados auxiliares | Um produto com campo adicional, um override, um alerta, meta 60, nota 3, tema escuro e perfil da outra conta preservados |
| Nova escrita depois de zerar | Restauração recusada enquanto o novo movimento existia |
| Permissão alterada após reset | A restauração manteve o valor posterior. Repetição devolveu restored |
| Reversão | Retenção desativada recusou o reset. Uma nova instância sem habilitação consultou e restaurou a cópia anterior |
| HTTP | Sem cabeçalhos 409, anônimo 401, outra conta 404 na consulta e 409 na restauração, frase incorreta 400. Reinício após ignorar o corpo do POST permitiu recuperar cleared e restoreId. Restauração 200 com um movimento e recibo original acessível |

No Flutter, onda2_portfolio_api_reset_and_admin_test.dart injeta perda de resposta Dio e confere um único POST. O cartão é exercitado em 360, 390, 1200 e 1440 nos dois temas, com erro, bloqueio de leitura, frase e revisão. A perda do corpo HTTP, a exceção de rede simulada e a interrupção da preparação são ensaios distintos. Não houve interrupção física de rede em dispositivo ou validação de armazenamento faturado.
