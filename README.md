# Cloud Deployment and Server Hardening

[![CI](https://github.com/Whtehat/aws-docker-portfolio-deployment/actions/workflows/ci.yml/badge.svg)](https://github.com/Whtehat/aws-docker-portfolio-deployment/actions/workflows/ci.yml)

A portfolio website deployed on **AWS EC2 Ubuntu** with **Docker** and **Nginx**, secured with SSH key-only access, UFW firewall rules and automatic security updates, and maintained with Bash automation.

## Live verification

Verified on **26 December 2026**:

- EC2 instance running with **3/3 status checks passed**
- Docker container `mysite:1.0` up for **9 days**
- UFW active with default deny for incoming traffic
- SSH root login and password authentication disabled
- Nginx returned **HTTP 200 OK**

Confidential names, account details, instance IDs and IP addresses are blurred in the evidence screenshots.

## Architecture

```text
Visitor
   |
   | HTTP :80
   v
AWS Security Group
   |
   v
EC2 Ubuntu Server
   |-- UFW firewall
   |-- SSH key-only administration
   |-- Docker and Docker Compose
         |
         v
      Nginx container
         |
         v
      Static portfolio website
```

## Technology

- AWS EC2
- Ubuntu Linux
- Docker and Docker Compose
- Nginx
- Bash
- Cron
- UFW
- Git and GitHub
- HTML and CSS

## Project structure

```text
.
├── Dockerfile
├── compose.yaml
├── .github/workflows/ci.yml
├── .env.example
├── README.md
├── docs/
│   └── hardening.md
├── evidence/
│   ├── aws-ec2-running-blurred.png
│   ├── aws-security-group-blurred.png
│   ├── docker-ufw-nginx-200-blurred.png
│   └── ssh-hardening-blurred.png
├── scripts/
│   ├── backup.sh
│   ├── deploy.sh
│   └── healthcheck.sh
└── site/
    ├── about.html
    ├── contact.html
    ├── health.txt
    ├── images/
    ├── index.html
    ├── projects.html
    └── style.css
```

## Run locally or on a server

```bash
docker build -t mysite:1.0 .
docker run -d --name portfolio --restart unless-stopped -p 80:80 mysite:1.0
docker ps
curl -I http://localhost
curl http://localhost/health.txt
```

Expected health response:

```text
OK
```

## Run with Docker Compose

Docker Compose defines the service, image, restart policy, environment variables, port mapping and health check in one file.

```bash
cp .env.example .env
docker compose config
docker compose up -d --build
docker compose ps
curl -I http://localhost
curl http://localhost/health.txt
docker compose logs -f portfolio
```

Stop the service without deleting the image:

```bash
docker compose down
```

Change `HTTP_PORT` in `.env` if port 80 is already in use. Never commit a real `.env` file containing secrets.

## Continuous integration

GitHub Actions runs on every push and pull request to `main`. The workflow validates the Bash scripts and Docker Compose configuration, builds and starts the portfolio service, checks the homepage and `/health.txt`, prints container logs on failure, and stops the service afterwards.

## Automation

- `scripts/deploy.sh` builds the image, replaces the container and runs a health check.
- `scripts/healthcheck.sh` checks `/health.txt`, logs the result and returns exit code `0` for healthy or `1` for failure.
- `scripts/backup.sh` creates a timestamped `tar.gz` backup of the site and keeps the newest three backups.

Example cron entries, using the real project path on the server:

```cron
*/5 * * * * /home/ubuntu/aws-docker-portfolio-deployment/scripts/healthcheck.sh >> /home/ubuntu/aws-docker-portfolio-deployment/logs/cron-healthcheck.log 2>&1
0 2 * * * /home/ubuntu/aws-docker-portfolio-deployment/scripts/backup.sh >> /home/ubuntu/aws-docker-portfolio-deployment/logs/cron-backup.log 2>&1
```

## Security controls

- SSH access restricted to authorised source addresses in the AWS security group
- SSH key authentication only
- `PermitRootLogin no`
- `PasswordAuthentication no`
- UFW active with default deny incoming
- HTTP published through Docker on port 80
- Automatic security updates enabled
- No private keys, passwords, AWS credentials or unblurred server addresses in this repository

See [docs/hardening.md](docs/hardening.md) for the verification commands.

## Evidence

### EC2 instance running

![EC2 instance running with status checks passed](evidence/aws-ec2-running-blurred.png)

### Security group rules

![AWS security group with restricted SSH access](evidence/aws-security-group-blurred.png)

### SSH hardening

![SSH root and password login disabled](evidence/ssh-hardening-blurred.png)

### Docker, UFW and Nginx verification

![Docker container, UFW status and Nginx HTTP 200 response](evidence/docker-ufw-nginx-200-blurred.png)

## Author

**Rayan Rashid** — Junior DevOps Engineer based in Lahore, Pakistan, available for remote work.

- GitHub: https://github.com/Whtehat
- LinkedIn: https://www.linkedin.com/in/rayan-rashid-/
