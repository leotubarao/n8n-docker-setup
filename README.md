# n8n Docker Setup

> 🇧🇷 **For detailed instructions in Portuguese, see [INSTALACAO.md](INSTALACAO.md)**

## Table of Contents

- [Prerequisites](#prerequisites)
- [Quick Installation](#quick-installation)
- [Detailed Installation](#detailed-installation)
- [Makefile Commands](#makefile-commands)
- [Project Structure](#project-structure)
- [Troubleshooting](#troubleshooting)
- [Backup and Restore](#backup-and-restore)
- [Updates](#updates)
- [Additional Resources](#additional-resources)

## Prerequisites

You need to have installed on your machine:

- **Docker** (version 20.10 or higher)
- **Docker Compose** (version 2.0 or higher)
- **Make** (optional, but recommended to simplify commands)

### Check installation

```bash
docker --version
docker compose version
make --version  # Optional
```

---

## Quick Installation

If you're already familiar with Docker and just want to get started quickly:

```bash
# 1. Configure environment
make init  # Creates .env from .env.example
nano .env  # Edit and configure passwords

# 2. Build and start
make build
make up

# 3. Access
# Open http://localhost:5678 in your browser
```

---

## Detailed Installation

### Step 1: Configure Environment Variables

First, create your configuration file from the template:

```bash
# If .env file doesn't exist, use:
make init
# or
cp .env.example .env

# Edit the file
nano .env
# or use your preferred editor
code .env
```

**Required variables to configure:**

| Variable                 | Description         | Example       |
| ------------------------ | ------------------- | ------------- |
| `DB_POSTGRESDB_USER`     | PostgreSQL user     | `n8n_user`    |
| `DB_POSTGRESDB_PASSWORD` | PostgreSQL password | `S3cureP@ss!` |
| `DB_POSTGRESDB_DATABASE` | Database name       | `n8n`         |
| `REDIS_PASSWORD`         | Redis password      | `R3d1sP@ss!`  |
| `MINIO_ROOT_USER`        | MinIO user          | `minioadmin`  |
| `MINIO_ROOT_PASSWORD`    | MinIO password      | `M1n10P@ss!`  |

**Optional variables:**

| Variable                  | Description             | Example                             |
| ------------------------- | ----------------------- | ----------------------------------- |
| `GENERIC_TIMEZONE`        | Timezone                | `America/Sao_Paulo` or `UTC`        |
| `CLOUDFLARE_TUNNEL_TOKEN` | Cloudflare Tunnel token | `eyJ...` (leave empty if not using) |

**⚠️ Important:** Use strong and unique passwords for each service!

### Step 2: Build and Start Containers

#### Option A: Using Makefile (✅ Recommended)

```bash
# See all available commands
make help

# Build Docker images
make build

# Start all services
make up

# View logs in real-time
make logs-n8n
```

#### Option B: Using Docker Compose Directly

```bash
# Build images
docker compose build

# Start services
docker compose up -d

# View logs
docker compose logs -f n8n
```

### Step 3: Verify It's Working

Wait a few seconds and check the logs:

```bash
# With Make
make logs-n8n

# Without Make
docker compose logs -f n8n
```

You should see the message:

```
Editor is now accessible via:
http://localhost:5678
```

### Step 4: Access n8n

Open your browser and go to:

```
http://localhost:5678
```

On first access, you'll need to:

1. Create an administrator account
2. Configure your preferences
3. Start creating workflows!

---

## Makefile Commands

The Makefile simplifies environment management. All commands have native Docker Compose alternatives if you don't have Make installed.

Run `make help` to see all available commands.

### Service Management

```bash
# Build Docker images
make build
# Without Make: docker compose build

# Start all services
make up
# Without Make: docker compose up -d

# Stop all services
make down
# Without Make: docker compose down

# Restart all services
make restart
# Without Make: docker compose restart

# Show container status
make status
# Without Make: docker compose ps
```

### Logs and Debugging

```bash
# View logs from all services
make logs
# Without Make: docker compose logs -f

# View n8n logs only
make logs-n8n
# Without Make: docker compose logs -f n8n

# View PostgreSQL logs
make logs-postgres
# Without Make: docker compose logs -f postgres

# View Redis logs
make logs-redis
# Without Make: docker compose logs -f redis
```

### Container Access

```bash
# Open shell in n8n container
make shell
# Without Make: docker compose exec n8n sh

# Open PostgreSQL shell
make shell-postgres
# Without Make: docker compose exec postgres psql -U <your_user> -d <your_database>
# (replace <your_user> and <your_database> with values from your .env)

# Open Redis CLI
make shell-redis
# Without Make: docker compose exec redis redis-cli -a <your_password>
# (replace <your_password> with the password from your .env)
```

### Maintenance

```bash
# Update n8n to latest version
make update
# Without Make: docker compose down && docker compose build --no-cache && docker compose up -d

# Rebuild everything from scratch
make rebuild
# Without Make: docker compose down && docker compose build --no-cache && docker compose up -d

# Stop and remove volumes (⚠️ deletes data!)
make clean
# Without Make: docker compose down -v

# Fix .n8n directory permissions
make fix-permissions
# Without Make: sudo chown -R 1000:1000 .n8n && sudo chmod 700 .n8n

# Validate docker-compose.yml configuration
make validate
# Without Make: docker compose config
```

### Backup and Restore

```bash
# Backup database
make backup-db
# Without Make:
# mkdir -p backups
# docker compose exec postgres pg_dump -U <your_user> <your_database> > backups/n8n_backup_$(date +%Y%m%d_%H%M%S).sql

# Restore backup
make restore-db FILE=backups/file.sql
# Without Make: docker compose exec -T postgres psql -U <your_user> <your_database> < backups/file.sql
```

### Initialization

```bash
# Create .env from .env.example
make init
# Without Make: cp .env.example .env
```

---

## Project Structure

```
.
├── README.md                    # This file (English guide)
├── INSTALACAO.md               # Complete installation guide (Portuguese)
├── Makefile                    # Management commands
├── docker-compose.yml          # Service configuration
├── .env                        # Your environment variables (not versioned)
├── .env.example                # Environment variables template
├── .gitignore                  # Git ignore rules
├── config/
│   └── n8n/
│       ├── Dockerfile          # Custom n8n image
│       └── fix-permissions.sh  # Permission fix script
├── .n8n/                       # n8n data (created automatically)
├── images/                     # Image storage
└── backups/                    # Database backups (created by make backup-db)
```

### About the Structure

- **Custom Dockerfile**: Includes automatic permission fixes
- **fix-permissions.sh**: Script executed on container startup
- **.n8n/**: Contains workflows, credentials, and settings
- **Docker Volumes**: PostgreSQL and Redis use named volumes for persistence

---

## Service Structure

After starting, you'll have the following containers running:

| Service     | Container         | Port | Description                  |
| ----------- | ----------------- | ---- | ---------------------------- |
| n8n         | `n8n_app`         | 5678 | n8n web interface            |
| PostgreSQL  | `n8n_postgres`    | -    | Database (internal network)  |
| Redis       | `n8n_redis`       | -    | Task queue and cache         |
| MinIO       | `n8n_minio`       | 9000 | S3-compatible storage        |
| Cloudflared | `n8n_cloudflared` | -    | Cloudflare Tunnel (optional) |

### Network and Communication

All services are on the same Docker network (`n8n_network`), allowing internal communication by service name.

---

## Troubleshooting

### Permission Error in .n8n Directory

```bash
# With Make
make fix-permissions

# Without Make
sudo chown -R 1000:1000 .n8n
sudo chmod 700 .n8n
```

### Container Won't Start

```bash
# View detailed logs (with Make)
make logs-n8n

# View detailed logs (without Make)
docker compose logs n8n

# Rebuild from scratch (with Make)
make rebuild

# Rebuild from scratch (without Make)
docker compose down
docker compose build --no-cache
docker compose up -d
```

### Clean Everything and Start Over

```bash
# WARNING: This will delete all data!

# With Make
make clean

# Without Make
docker compose down -v

# Remove .n8n directory and rebuild
sudo rm -rf .n8n
docker compose up -d --build
```

### Verify Environment Variables are Correct

```bash
# With Make
make validate

# Without Make
docker compose config
```

## Backup and Restore

### Creating a Backup

```bash
# Create database backup (with Make)
make backup-db

# Create database backup (without Make)
mkdir -p backups
docker compose exec postgres pg_dump -U <your_user> <your_database> > backups/n8n_backup_$(date +%Y%m%d_%H%M%S).sql
# Replace <your_user> and <your_database> with values from your .env
```

The backup will be saved in `backups/n8n_backup_YYYYMMDD_HHMMSS.sql`

**Important:** The backup includes:

- ✅ Workflows
- ✅ Credentials (encrypted)
- ✅ Executions
- ✅ Settings

**Does not include:**

- ❌ Files in `./images/`
- ❌ `.env` settings

For a complete backup:

```bash
# Backup database
make backup-db  # or use the docker compose command above

# Copy important files
cp -r images backups/images_$(date +%Y%m%d_%H%M%S)
cp .env backups/env_$(date +%Y%m%d_%H%M%S)
```

### Restoring a Backup

```bash
# Restore from a specific backup file (with Make)
make restore-db FILE=backups/n8n_backup_20241117_120000.sql

# Restore from a specific backup file (without Make)
docker compose exec -T postgres psql -U <your_user> <your_database> < backups/n8n_backup_20241117_120000.sql
# Replace <your_user> and <your_database> with values from your .env
```

**⚠️ Warning:** Restoring a backup overwrites all current data!

---

## Updates

### Update n8n to Latest Version

The `make update` command does:

1. Downloads the latest n8n base image
2. Stops the n8n service (keeps database and redis running)
3. Rebuilds the custom image
4. Restarts n8n

```bash
# With Make
make update

# Without Make
docker compose down
docker compose build --no-cache
docker compose up -d
```

### Detailed Manual Process

If you prefer to do it manually with more control:

```bash
# 1. Backup before updating (with Make)
make backup-db
# or without Make:
# mkdir -p backups && docker compose exec postgres pg_dump -U <user> <database> > backups/n8n_backup_$(date +%Y%m%d_%H%M%S).sql

# 2. Download new image
docker pull n8nio/n8n:latest

# 3. Stop services
docker compose down

# 4. Rebuild
docker compose build --no-cache

# 5. Start
docker compose up -d
```

---

## Stopping Services

```bash
make down
# or
docker compose down
```

## Complete Uninstall

```bash
# Stop containers and remove volumes
docker compose down -v

# Remove images
docker rmi n8n-n8n_app

# Remove directories (CAREFUL!)
sudo rm -rf .n8n backups
```

## Additional Resources

### Documentation

- 🇧🇷 [INSTALACAO.md](INSTALACAO.md) - Complete guide in Portuguese
- 📖 [n8n Documentation](https://docs.n8n.io) - Official documentation
- 💬 [n8n Community](https://community.n8n.io) - Community forum
- 🐙 [n8n GitHub](https://github.com/n8n-io/n8n) - Source code

### Next Steps

1. ✅ Configure your first workflow
2. 🔐 Set up credentials for your integrations
3. 🪝 Configure webhooks if needed
4. 🌐 Configure Cloudflare Tunnel for external access (optional)
5. 💾 Set up automatic backups (cron job)
6. 📊 Configure monitoring (optional)

### Cloudflare Tunnel (External Access)

If you configured a Cloudflare Tunnel token, your n8n will be accessible externally through the domain configured in Cloudflare.

### Security

- ✅ Use strong and unique passwords
- ✅ Keep `.env` secure and never share it
- ✅ Make regular backups
- ✅ Keep n8n updated
- ✅ Use HTTPS in production (via Cloudflare Tunnel or reverse proxy)

---

## Support

If you encounter problems:

1. Check the [Troubleshooting](#troubleshooting) section
2. Check logs: `make logs-n8n`
3. Validate configuration: `make validate`
4. Seek help in the [n8n community](https://community.n8n.io)

---

**Made with ❤️ for workflow automation**
