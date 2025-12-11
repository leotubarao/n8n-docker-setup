# Guia de Instalação - n8n com Docker

> 🇺🇸 **For English overview, see [README.md](README.md)**

## Índice

- [Pré-requisitos](#pré-requisitos)
- [Instalação Rápida](#instalação-rápida)
- [Instalação Detalhada](#instalação-detalhada)
- [Comandos do Makefile](#comandos-do-makefile)
- [Estrutura do Projeto](#estrutura-do-projeto)
- [Resolução de Problemas](#resolução-de-problemas)
- [Backup e Restore](#backup-e-restore)
- [Atualização](#atualização)
- [Recursos Adicionais](#recursos-adicionais)

## Pré-requisitos

Você precisa ter instalado na sua máquina:

- **Docker** (versão 20.10 ou superior)
- **Docker Compose** (versão 2.0 ou superior)
- **Make** (opcional, mas recomendado para facilitar os comandos)

### Verificar instalação

```bash
docker --version
docker compose version
make --version  # Opcional
```

---

## Instalação Rápida

Se você já conhece Docker e quer apenas iniciar rapidamente:

```bash
# 1. Configurar ambiente
make init  # Cria .env a partir do .env.example
nano .env  # Edite e configure as senhas

# 2. Construir e iniciar
make build
make up

# 3. Acessar
# Abra http://localhost:5678 no navegador
```

---

## Instalação Detalhada

### Passo 1: Configure as Variáveis de Ambiente

Primeiro, crie seu arquivo de configuração a partir do template:

```bash
# Se o arquivo .env não existir, use:
make init
# ou
cp .env.example .env

# Edite o arquivo
nano .env
# ou use seu editor preferido
code .env
```

**Variáveis obrigatórias para configurar:**

| Variável                 | Descrição             | Exemplo       |
| ------------------------ | --------------------- | ------------- |
| `DB_POSTGRESDB_USER`     | Usuário do PostgreSQL | `n8n_user`    |
| `DB_POSTGRESDB_PASSWORD` | Senha do PostgreSQL   | `S3nh@F0rt3!` |
| `DB_POSTGRESDB_DATABASE` | Nome do banco         | `n8n`         |
| `REDIS_PASSWORD`         | Senha do Redis        | `R3d1sP@ss!`  |
| `MINIO_ROOT_USER`        | Usuário do MinIO      | `minioadmin`  |
| `MINIO_ROOT_PASSWORD`    | Senha do MinIO        | `M1n10P@ss!`  |

**Variáveis opcionais:**

| Variável                  | Descrição                  | Exemplo                            |
| ------------------------- | -------------------------- | ---------------------------------- |
| `GENERIC_TIMEZONE`        | Fuso horário               | `America/Sao_Paulo` ou `UTC`       |
| `CLOUDFLARE_TUNNEL_TOKEN` | Token do Cloudflare Tunnel | `eyJ...` (deixe vazio se não usar) |

**⚠️ Importante:** Use senhas fortes e únicas para cada serviço!

### Passo 2: Construa e Inicie os Containers

#### Opção A: Usando Makefile (✅ Recomendado)

```bash
# Ver todos os comandos disponíveis
make help

# Construir as imagens Docker
make build

# Iniciar todos os serviços
make up

# Ver os logs em tempo real
make logs-n8n
```

#### Opção B: Usando Docker Compose Diretamente

```bash
# Construir as imagens
docker compose build

# Iniciar os serviços
docker compose up -d

# Ver os logs
docker compose logs -f n8n
```

### Passo 3: Verifique se está Funcionando

Aguarde alguns segundos e verifique os logs:

```bash
# Com Make
make logs-n8n

# Sem Make
docker compose logs -f n8n
```

Você deve ver a mensagem:

```
Editor is now accessible via:
http://localhost:5678
```

### Passo 4: Acesse o n8n

Abra seu navegador e acesse:

```
http://localhost:5678
```

Na primeira vez, você precisará:

1. Criar uma conta de administrador
2. Configurar suas preferências
3. Começar a criar workflows!

---

## Comandos do Makefile

O Makefile facilita o gerenciamento do ambiente. Todos os comandos têm alternativas nativas do Docker Compose caso você não tenha Make instalado.

Execute `make help` para ver todos os comandos disponíveis.

### Gerenciamento de Serviços

```bash
# Construir as imagens Docker
make build
# Sem Make: docker compose build

# Iniciar todos os serviços
make up
# Sem Make: docker compose up -d

# Parar todos os serviços
make down
# Sem Make: docker compose down

# Reiniciar todos os serviços
make restart
# Sem Make: docker compose restart

# Ver status dos containers
make status
# Sem Make: docker compose ps
```

### Logs e Debugging

```bash
# Ver logs de todos os serviços
make logs
# Sem Make: docker compose logs -f

# Ver logs apenas do n8n
make logs-n8n
# Sem Make: docker compose logs -f n8n

# Ver logs do PostgreSQL
make logs-postgres
# Sem Make: docker compose logs -f postgres

# Ver logs do Redis
make logs-redis
# Sem Make: docker compose logs -f redis
```

### Acesso aos Containers

```bash
# Abrir shell no container do n8n
make shell
# Sem Make: docker compose exec n8n sh

# Abrir shell do PostgreSQL
make shell-postgres
# Sem Make: docker compose exec postgres psql -U <seu_usuario> -d <seu_banco>
# (substitua <seu_usuario> e <seu_banco> pelos valores do seu .env)

# Abrir Redis CLI
make shell-redis
# Sem Make: docker compose exec redis redis-cli -a <sua_senha>
# (substitua <sua_senha> pela senha do seu .env)
```

### Manutenção

```bash
# Atualizar n8n para última versão
make update
# Sem Make: docker compose down && docker compose build --no-cache && docker compose up -d

# Reconstruir tudo do zero
make rebuild
# Sem Make: docker compose down && docker compose build --no-cache && docker compose up -d

# Parar e remover volumes (⚠️ apaga dados!)
make clean
# Sem Make: docker compose down -v

# Corrigir permissões do diretório .n8n
make fix-permissions
# Sem Make: sudo chown -R 1000:1000 .n8n && sudo chmod 700 .n8n

# Validar configuração do docker-compose.yml
make validate
# Sem Make: docker compose config
```

### Backup e Restore

```bash
# Fazer backup do banco de dados
make backup-db
# Sem Make:
# mkdir -p backups
# docker compose exec postgres pg_dump -U <seu_usuario> <seu_banco> > backups/n8n_backup_$(date +%Y%m%d_%H%M%S).sql

# Restaurar backup
make restore-db FILE=backups/arquivo.sql
# Sem Make: docker compose exec -T postgres psql -U <seu_usuario> <seu_banco> < backups/arquivo.sql
```

### Inicialização

```bash
# Criar .env a partir do .env.example
make init
# Sem Make: cp .env.example .env
```

---

## Estrutura do Projeto

```
.
├── README.md                    # Overview em inglês
├── INSTALACAO.md               # Este arquivo (guia completo em português)
├── Makefile                    # Comandos de gerenciamento
├── docker-compose.yml          # Configuração dos serviços
├── .env                        # Suas variáveis de ambiente (não versionado)
├── .env.example                # Template de variáveis de ambiente
├── .gitignore                  # Arquivos ignorados pelo Git
├── config/
│   └── n8n/
│       ├── Dockerfile          # Imagem customizada do n8n
│       └── fix-permissions.sh  # Script de correção de permissões
├── .n8n/                       # Dados do n8n (criado automaticamente)
├── images/                     # Armazenamento de imagens
└── backups/                    # Backups do banco (criado pelo make backup-db)
```

### Sobre a Estrutura

- **Dockerfile customizado**: Inclui correção automática de permissões
- **fix-permissions.sh**: Script executado na inicialização do container
- **.n8n/**: Contém workflows, credenciais e configurações
- **Volumes Docker**: PostgreSQL e Redis usam volumes nomeados para persistência

---

## Estrutura dos Serviços

Após iniciar, você terá os seguintes containers rodando:

| Serviço     | Container         | Porta | Descrição                     |
| ----------- | ----------------- | ----- | ----------------------------- |
| n8n         | `n8n_app`         | 5678  | Interface web do n8n          |
| PostgreSQL  | `n8n_postgres`    | -     | Banco de dados (rede interna) |
| Redis       | `n8n_redis`       | -     | Fila de tarefas e cache       |
| MinIO       | `n8n_minio`       | 9000  | Armazenamento S3-compatible   |
| Cloudflared | `n8n_cloudflared` | -     | Túnel Cloudflare (opcional)   |

### Rede e Comunicação

Todos os serviços estão na mesma rede Docker (`n8n_network`), permitindo comunicação interna por nome de serviço.

---

## Resolução de Problemas

### Erro de Permissão no Diretório .n8n

```bash
# Com Make
make fix-permissions

# Sem Make
sudo chown -R 1000:1000 .n8n
sudo chmod 700 .n8n
```

### Container não inicia

```bash
# Ver logs detalhados (com Make)
make logs-n8n

# Ver logs detalhados (sem Make)
docker compose logs n8n

# Reconstruir do zero (com Make)
make rebuild

# Reconstruir do zero (sem Make)
docker compose down
docker compose build --no-cache
docker compose up -d
```

### Limpar tudo e começar de novo

```bash
# ATENÇÃO: Isso vai apagar todos os dados!

# Com Make
make clean

# Sem Make
docker compose down -v

# Remover diretório .n8n e reconstruir
sudo rm -rf .n8n
docker compose up -d --build
```

### Verificar se as variáveis de ambiente estão corretas

```bash
# Com Make
make validate

# Sem Make
docker compose config
```

## Backup e Restore

### Fazer Backup

```bash
# Criar backup do banco de dados (com Make)
make backup-db

# Criar backup do banco de dados (sem Make)
mkdir -p backups
docker compose exec postgres pg_dump -U <seu_usuario> <seu_banco> > backups/n8n_backup_$(date +%Y%m%d_%H%M%S).sql
# Substitua <seu_usuario> e <seu_banco> pelos valores do seu .env
```

O backup será salvo em `backups/n8n_backup_YYYYMMDD_HHMMSS.sql`

**Importante:** O backup inclui:

- ✅ Workflows
- ✅ Credenciais (criptografadas)
- ✅ Execuções
- ✅ Configurações

**Não inclui:**

- ❌ Arquivos em `./images/`
- ❌ Configurações do `.env`

Para backup completo:

```bash
# Fazer backup do banco
make backup-db  # ou use o comando docker compose acima

# Copiar arquivos importantes
cp -r images backups/images_$(date +%Y%m%d_%H%M%S)
cp .env backups/env_$(date +%Y%m%d_%H%M%S)
```

### Restaurar Backup

```bash
# Restaurar de um arquivo de backup específico (com Make)
make restore-db FILE=backups/n8n_backup_20241117_120000.sql

# Restaurar de um arquivo de backup específico (sem Make)
docker compose exec -T postgres psql -U <seu_usuario> <seu_banco> < backups/n8n_backup_20241117_120000.sql
# Substitua <seu_usuario> e <seu_banco> pelos valores do seu .env
```

**⚠️ Atenção:** Restaurar um backup sobrescreve todos os dados atuais!

---

## Atualização

### Atualizar n8n para Última Versão

O comando `make update` faz:

1. Baixa a última imagem base do n8n
2. Para o serviço n8n (mantém banco e redis rodando)
3. Reconstrói a imagem customizada
4. Reinicia o n8n

```bash
# Com Make
make update

# Sem Make
docker compose down
docker compose build --no-cache
docker compose up -d
```

### Processo Manual Detalhado

Se preferir fazer manualmente com mais controle:

```bash
# 1. Fazer backup antes de atualizar (com Make)
make backup-db
# ou sem Make:
# mkdir -p backups && docker compose exec postgres pg_dump -U <usuario> <banco> > backups/n8n_backup_$(date +%Y%m%d_%H%M%S).sql

# 2. Baixar nova imagem
docker pull n8nio/n8n:latest

# 3. Parar serviços
docker compose down

# 4. Reconstruir
docker compose build --no-cache

# 5. Iniciar
docker compose up -d
```

---

## Parar os Serviços

```bash
make down
# ou
docker compose down
```

## Desinstalar Completamente

```bash
# Parar containers e remover volumes
docker compose down -v

# Remover imagens
docker rmi n8n-n8n_app

# Remover diretórios (CUIDADO!)
sudo rm -rf .n8n backups
```

## Recursos Adicionais

### Documentação

- 🇺🇸 [README.md](README.md) - Overview em inglês
- 📖 [n8n Documentation](https://docs.n8n.io) - Documentação oficial
- 💬 [n8n Community](https://community.n8n.io) - Fórum da comunidade
- 🐙 [n8n GitHub](https://github.com/n8n-io/n8n) - Código fonte

### Próximos Passos

1. ✅ Configure seu primeiro workflow
2. 🔐 Configure credenciais para suas integrações
3. 🪝 Configure webhooks se necessário
4. 🌐 Configure Cloudflare Tunnel para acesso externo (opcional)
5. 💾 Configure backups automáticos (cron job)
6. 📊 Configure monitoramento (opcional)

### Cloudflare Tunnel (Acesso Externo)

Se você configurou um token do Cloudflare Tunnel, seu n8n estará acessível externamente através do domínio configurado no Cloudflare.

### Segurança

- ✅ Use senhas fortes e únicas
- ✅ Mantenha o `.env` seguro e nunca o compartilhe
- ✅ Faça backups regulares
- ✅ Mantenha o n8n atualizado
- ✅ Use HTTPS em produção (via Cloudflare Tunnel ou reverse proxy)

---

## Suporte

Se você encontrar problemas:

1. Verifique a seção [Resolução de Problemas](#resolução-de-problemas)
2. Consulte os logs: `make logs-n8n`
3. Valide a configuração: `make validate`
4. Procure ajuda na [comunidade n8n](https://community.n8n.io)

---

**Feito com ❤️ para automação de workflows**
