# Plugins ASI no cliente local EMI

Feche o cliente antes de trocar de modo. Com o servidor local ativo, execute `iniciar-asi.cmd` na raiz do projeto. O atalho define `EMI_ASI=1` apenas para essa execução e solicita conexão a 127.0.0.1 na porta 22010. A abertura normal do executável mantém o carregador inativo.

Somente a compilação customizada inclui o carregador. Use apenas plugins x86 confiáveis. Eles executam código nativo com as permissões do jogo, podem entrar em conflito com o MTA e não ficam isolados do sistema. Mantenha essa sessão no servidor de desenvolvimento.

Coloque os arquivos `.asi` e suas dependências diretamente em `Bin\asi`. O cliente carrega os plugins em ordem alfabética, sem distinguir maiúsculas de minúsculas. O arquivo `enabled.txt` é ignorado, inclusive se uma linha estiver comentada. Para desativar um plugin, mova-o para uma subpasta como `Bin\asi\desativados`. Links simbólicos e subpastas ficam fora da busca. Reinicie o cliente após as mudanças. Confira `Bin\asi\loader.log` para distinguir uma tentativa de carga de uma carga concluída.

## Fastman92 Limit Adjuster 7.6

Pacote da [página do autor](https://www.fastman92.com/fastman92-limit-adjuster/). Copie para `Bin\asi` o arquivo `$fastman92limitAdjuster.asi` e as três DLLs de WIN_X86, mais a pasta data de additional_files/GTA_SA. O repositório não inclui o plugin. A configuração inicial de `fastman92limitAdjuster_GTASA.ini` é mínima.

```ini
[MAIN]
author = fastman92
```

Aguarde o botão Continue na janela do autor. Consulte `Bin\asi\fastman92limitAdjuster.log` para verificar a detecção do jogo. O teste usa os limites do código EMI, sem ativar alterações opcionais de mapas, modelos ou caminhos do Fastman92.
