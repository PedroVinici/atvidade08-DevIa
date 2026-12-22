# Sensor de qualidade para o clsx

O [clsx](https://github.com/lukeed/clsx/tree/925494cf31bcd97d3337aacd34e659e80cae7fe2) é uma biblioteca JavaScript MIT que transforma argumentos variados em uma sequência de classes CSS. A atividade usa a versão 2.1.1 em macOS, Git 2.56.1, OpenCode 1.19.0 e ESLint 9.39.5. O build inicial funcionou e os 32 testes passaram com Node 18.20.8. O carregador legado esm falhou no Node 25. O sensor usa o Node 18 instalado pelo nvm para manter a compatibilidade.

## Problema e decisão anterior ao agente

Em [src/index.js original](https://github.com/lukeed/clsx/blob/925494cf31bcd97d3337aacd34e659e80cae7fe2/src/index.js#L1-L27), toVal identificava o tipo, percorria arrays recursivamente, filtrava chaves de objetos e inseria espaços. Um array com itens vazios exige distinguir o valor de entrada do resultado da recursão. Por exemplo, um array vazio é verdadeiro em uma condição, mas produz uma string vazia. Inserir o separador antes de verificar o resultado introduziria um espaço indevido. Essa interação entre decisões aninhadas confirma o problema de manutenção apontado pelo ESLint.

Fixei a complexidade ciclomática clássica em **no máximo 7 por função** de src. A regra parte de 1 e soma decisões, inclusive operadores lógicos. A função pública clsx já resolve a iteração e os separadores com 5. O teto permite duas decisões adicionais e exige separar parte dos 12 caminhos medidos em toVal. Aplicá-lo também às auxiliares evita transferir todo o problema para uma delas. É uma escolha local, sem pretensão de valer para qualquer projeto.

Exigi ainda 32 testes aprovados, zero erros ou avisos nas regras configuradas, nenhuma supressão e integridade dos arquivos protegidos. A única ocorrência inicial era a complexidade de toVal. Assim, exigir zero ocorrências também bloqueia qualquer alerta novo. Veja [linha de base](evidencias/antes.txt) e [configuração](eslint.config.cjs).

## Ciclo observado

1. O [prompt](evidencias/prompt.txt) pediu ao modelo opencode/deepseek-v4.1-flash-free uma tentativa inicial sobre o original. O plugin interceptou a simulação antes do Git. O diagnóstico indicou src/index.js, linha 1, valor 12 e máximo 7. Os testes passaram e o sensor saiu com 1.
2. O agente leu e editou apenas src/index.js. Extraiu addPart, fromArray e fromObject. Na segunda tentativa o sensor saiu com 0 e liberou somente a simulação. A primeira reprovação foi do original, sem tentativa intermediária de refatoração reprovada.
3. A [transcrição](evidencias/agente.txt), os [dois retornos](evidencias/ciclo.txt), o [diff](evidencias/refatoracao.diff) e a [medição final](evidencias/depois.txt) registram o ciclo. A indicação de arquivos preparados na saída do dry-run é uma previsão. Nenhum commit foi criado.

| Métrica | Antes | Depois |
| --- | ---: | ---: |
| Complexidade de toVal | 12 | 6 |
| Maior complexidade em src | 12 | 6 |
| Alertas com o limite definido | 1 | 0 |
| Testes aprovados | 32 | 32 |
| clsx.mjs minificado e compactado com gzip | 241 B | 280 B |

Para obter os valores individuais abaixo do limite, uma execução diagnóstica separada usou a regra com teto zero. O critério do sensor permaneceu em 7.

## Como funciona o bloqueio

O [sensor](sensor) compara os arquivos com hashes locais em .git/sensor.json, procura diretivas de supressão, executa ESLint e roda a suíte uvu sob sandbox-exec, com restrições de escrita, rede e criação de processos. A saída 0 indica aprovação. O modo --indice confere também o conteúdo que o Git usará.

A [documentação de plugins](https://opencode.ai/docs/build/plugins/server/) evolui. Na interface instalada de @opencode-ai/plugin 1.19.0 usei tool.execute.before e a exceção da ferramenta para entregar o diagnóstico ao modelo. O [plugin](.opencode/plugins/sensor.ts) restringe leitura e escrita ao arquivo alvo e só libera o comando exato de simulação após aprovação. O aluno conserva o controle do commit real. Após o ciclo, reforcei a conferência do índice e da contagem de testes e passei a executar o sensor também nas tentativas de commit real antes da negativa.

Fora do OpenCode, [pre-commit](.githooks/pre-commit) e [prepare-commit-msg](.githooks/prepare-commit-msg) chamam o mesmo script. O segundo continua ativo com --no-verify. O dry-run sozinho não comprova esses hooks. Por isso executei ambos via git hook run em uma cópia temporária e testei diretamente a função do plugin com comandos proibidos, sem executá-los. Veja [controles positivos e negativos](evidencias/controles.txt) e [reprovação inicial pelo Git](evidencias/git-original.txt).

## Revisão do diff

**Eu pediria ajustes antes de incorporar a mudança ao projeto original.** A separação facilita revisar a recursão e preserva os exports, a ordem dos elementos, a iteração for...in e o filtro de resultados vazios. As auxiliares têm complexidade 2, 4 e 3. A API pública continua com 5. Entretanto, os 39 bytes extras representam cerca de 16% no módulo compactado de uma biblioteca que destaca o tamanho reduzido. Pediria uma comparação de desempenho em arrays aninhados e uma tentativa de reduzir o custo de addPart antes de aprovar a incorporação. Para o critério desta atividade o resultado está aprovado.

O limite por função pode premiar fragmentação excessiva. Os testes não provam equivalência em todas as entradas, nem cobrem exaustão da pilha em estruturas profundas. A busca textual pode bloquear uma menção inocente a uma diretiva. As regras cobrem apenas os diagnósticos configurados. Os hooks locais dependem da integridade do ambiente, das dependências, do plugin e de .git. Quem controla a máquina pode reconfigurar o Git. Para uma equipe, repetiria a validação em CI com uma referência protegida.

## Reprodução

Siga o [README](README.md) para montar o ambiente em uma cópia separada do clsx. A instalação original do npm sinalizou vulnerabilidades nas dependências de desenvolvimento. Use um ambiente isolado.

Para repetir a interação com o agente, execute no clone de teste após instalar o sensor e antes de aplicar o diff. A resposta do modelo pode variar.

```sh
opencode run -m opencode/deepseek-v4.1-flash-free "$(cat evidencias/prompt.txt)"
```

### Roteiro de apresentação

Mostre o exemplo do array vazio, a medição 12 e o limite 7. Abra o log das duas tentativas e o diff. Execute o sensor e destaque no relatório de controles a tentativa de supressão e o índice divergente. Termine discutindo o aumento de 39 bytes e a diferença entre aprovação automática e revisão humana.
