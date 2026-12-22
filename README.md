# Atividade 8 · Qualidade de software e agentes

O sensor bloqueou a função `toVal` com complexidade 12. Após a refatoração pelo OpenCode, a função ficou com complexidade 6 e os 32 testes passaram.

[Relatório](ATIVIDADE.md) · [Ciclo do agente](evidencias/agente.txt) · [Alterações em src/index.js](evidencias/refatoracao.diff) · [Controles](evidencias/controles.txt)

O projeto de referência é o [clsx 2.1.1 de Luke Edwards](https://github.com/lukeed/clsx/tree/925494cf31bcd97d3337aacd34e659e80cae7fe2), sob [licença MIT](https://github.com/lukeed/clsx/blob/925494cf31bcd97d3337aacd34e659e80cae7fe2/license). A entrega contém a refatoração em formato de diff. Os hooks, o sensor e os testes de controle devem rodar dentro da cópia de trabalho do clsx.

## Como reproduzir no macOS

Use Node 25 no terminal e Node 18.20.8 instalado via nvm para a suíte legada. A partir da raiz desta entrega, execute os blocos na mesma sessão. O clone temporário fica fora do repositório de entrega.

```sh
entrega="$PWD"
trabalho="$(mktemp -d)/clsx"
git clone https://github.com/lukeed/clsx.git "$trabalho"
cd "$trabalho"
git switch --detach 925494cf31bcd97d3337aacd34e659e80cae7fe2
cp -R "$entrega/.githooks" "$entrega/.opencode" "$entrega/evidencias" "$entrega/sensor" "$entrega/eslint.config.cjs" .
npm install --no-save --package-lock=false --no-audit eslint@9.39.5
git config --local core.hooksPath .githooks
./sensor --instalar
./sensor
```

A primeira execução deve reprovar o original com saída 1. Para verificar a solução registrada, aplique o diff na cópia temporária.

```sh
git apply evidencias/refatoracao.diff
./sensor
bash evidencias/verificar.sh
```

O sensor deve retornar 0. O último comando testa os bloqueios em outra cópia descartável.
