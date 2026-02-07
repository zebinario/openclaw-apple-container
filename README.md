# OpenClaw com Apple Container

Este repositório é um setup mínimo de Apple Container para rodar o OpenClaw. Ele constrói uma imagem usando o instalador oficial de 1 linha dentro do Dockerfile e executa o gateway com os mesmos parâmetros do script original.

**Requisitos (Host)**
- Apple Container CLI disponível como `container`
- `openssl` no host (usado para gerar o token do gateway quando não informado)

**Arquivos**
- `Dockerfile`: constrói uma imagem ARM64 slim e instala o OpenClaw via instalador oficial.
- `container-scripts/apple-container.sh`: constrói a imagem e executa o container com parâmetros configuráveis.
- `docer-setup-sh-original.txt`: cópia de referência do `docker-setup.sh` original.
- `.dockerignore`: lista mínima do contexto de build.

**Uso (rápido)**
```bash
bash container-scripts/apple-container.sh
```

O script faz:
1. Build da imagem para `linux/arm64` (sem cache).
2. Execução do container com volumes e variáveis de ambiente.
3. Onboarding interativo dentro do container.

**Configuração (Variáveis de Ambiente)**
- `OPENCLAW_IMAGE`: tag da imagem (padrão `openclaw:local`)
- `OPENCLAW_CONTAINER_NAME`: nome do container (padrão `openclaw`)
- `OPENCLAW_CONFIG_DIR`: diretório de config no host (padrão `$HOME/.openclaw`)
- `OPENCLAW_WORKSPACE_DIR`: diretório de workspace no host (padrão `$HOME/.openclaw/workspace`)
- `OPENCLAW_GATEWAY_PORT`: porta do gateway (padrão `18789`)
- `OPENCLAW_GATEWAY_BIND`: `loopback`, `lan` ou `0.0.0.0` (padrão `loopback`)
- `OPENCLAW_GATEWAY_TOKEN`: se não definido, um token aleatório é gerado
- `OPENCLAW_MEMORY`: memória do container (padrão `4g`)
- `OPENCLAW_CPUS`: quantidade de CPUs do container (padrão `4`)

Exemplo:
```bash
OPENCLAW_GATEWAY_BIND=lan OPENCLAW_GATEWAY_PORT=18789 bash apple-container.sh
```

**Acesso**
Se `OPENCLAW_GATEWAY_BIND=loopback`, use um túnel SSH:
`ssh -N -L 18789:127.0.0.1:18789 user@<host>`

Se `OPENCLAW_GATEWAY_BIND=lan` (ou `0.0.0.0`), acesse no Mac:
`http://localhost:18789/?token=<token>`

Se estiver acessando de outra máquina:
`http://<host>:18789/?token=<token>`

**Comandos Úteis**
- Logs: `container logs -f openclaw`
- Shell: `container exec -it openclaw /bin/bash`
- Health: `container exec -it openclaw openclaw status`

**Scripts (o que cada um faz)**
Na raiz do repositório:
- `install.sh`: instala atalhos globais `openclaw-*` no PATH.
- `uninstall.sh`: remove atalhos globais e arquivos copiados.

Em `container-scripts/`:
- `apple-container.sh`: build + run (script principal).
- `build.sh`: build + run (executa `apple-container.sh`).
- `start.sh`: inicia o container existente (não recria).
- `stop.sh`: para o container.
- `restart.sh`: reinicia o container existente.
- `logs.sh`: acompanha logs (`container logs -f`).
- `tui.sh`: abre o TUI do OpenClaw dentro do container.
- `shell.sh`: abre shell no container.
- `root-shell.sh`: abre shell como root.
- `status.sh`: executa `openclaw status`.
- `remove.sh`: remove container e imagem.
- `env.sh`: defaults de variáveis de ambiente (opcional).

O arquivo `container-scripts/env.sh` é carregado automaticamente por `apple-container.sh` e por todos os scripts.

**Instalação do Zero (passo a passo detalhado)**
1. Baixe o repositório/zip e entre na pasta:
```bash
cd /caminho/para/openclaw
```
2. Revise/ajuste os defaults (opcional) em `container-scripts/env.sh`.
   Dica: para acessar no Safari, use `OPENCLAW_GATEWAY_BIND=lan`.
   Se quiser instalar em outro diretório, exporte `OPENCLAW_CONFIG_DIR` antes de rodar o install.
3. Instale os atalhos globais:
```bash
./install.sh
```
   Isso:
   - copia os scripts para `~/.openclaw/container-scripts`
   - cria symlinks `openclaw-*` em `~/.local/bin`
   - adiciona um bloco no `~/.zprofile`
4. Recarregue o shell para aplicar o PATH:
```bash
source ~/.zprofile
```
5. Build + execução do container:
```bash
openclaw-build
```
6. Durante o onboarding, escolha:
   - Gateway bind: `lan` (para acesso via Safari)
   - Gateway auth: token
   - Gateway token: use o token impresso pelo script
   - Install Gateway daemon: No
7. Acesse a interface web no Safari:
```bash
http://localhost:18789/?token=<token>
```
8. (Opcional) Abra a interface TUI no terminal:
```bash
openclaw-tui
```

**Instalação/Desinstalação dos Atalhos Globais**
Instalar:
```bash
./install.sh
```
Desinstalar:
```bash
./uninstall.sh
```

**Uso Diário (exemplos)**
```bash
openclaw-start
openclaw-logs
openclaw-tui
openclaw-stop
```

**Desinstalação Completa**
1. Remova container e imagem:
```bash
openclaw-remove
```
2. Remova atalhos e scripts globais:
```bash
openclaw-uninstall
```

**Troubleshooting (Apple Container)**
- `container` não encontrado:
  instale/ative o Apple Container CLI e confirme que está no PATH.
- Build falha no download do instalador:
  verifique conectividade de rede, DNS e acesso a `https://openclaw.ai/install.sh`.
- `openclaw` não encontrado dentro do container:
  a instalação falhou. Rode `container exec -it openclaw /bin/bash` e valide `openclaw --version`.
- Porta inacessível em `loopback`:
  use o túnel SSH indicado na seção **Acesso**.
- Porta inacessível em `lan`:
  confirme `OPENCLAW_GATEWAY_BIND=lan`, libere firewall e use `container logs -f openclaw`.
