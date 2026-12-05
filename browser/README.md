# xorriso no navegador

Demo experimental que roda **Linux real** (kernel 7.x compilado para WebAssembly) direto no navegador, no estilo do [unkernel.dev](https://unkernel.dev/).

## Como funciona

Usa o SDK do projeto [unkernel](https://github.com/pithings/unkernel) (`npm package unkernel`).

- O **kernel Linux** roda como WebAssembly (não é emulação de PC).
- Os programas de usuário são binários aarch64 normais (Alpine/Debian).
- Tudo acontece no seu navegador, sem servidor.

## Como abrir

1. Ative o **GitHub Pages** no repositório (Settings → Pages → Branch `main` / pasta `/` ou `/browser`).
2. Ou abra o arquivo `index.html` localmente em um servidor (por causa dos módulos ES):
   ```bash
   cd browser
   npx serve
   ```
3. Acesse a página em um navegador compatível:
   - Chrome / Edge 137+
   - Firefox 153+
   - Safari 27+

## Limitações

- Requer suporte a **JSPI** no navegador.
- Primeira carga baixa o kernel + imagem Alpine (~15-20 MB).
- Rede no navegador precisa de proxy Wisp (não está ativada nesta demo simples).
- É uma demonstração, não substitui a ISO do xorriso.

## Próximos passos possíveis

- Integrar o terminal de IA (OpenCode) dentro da sessão.
- Disco persistente (OPFS/IndexedDB).
- Interface gráfica mais parecida com o unkernel.dev.
- Suporte a Debian em vez de Alpine.

Código do kernel e do emulador: [pithings/unkernel](https://github.com/pithings/unkernel) (GPL-2.0). SDK e esta página: MIT.
