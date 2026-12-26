# Server Hardening and Verification

This document records the security controls and the commands used to verify them. Use the real values on the server; never commit private keys, passwords, AWS credentials or unblurred IP addresses.

## AWS security group

- Allow HTTP on port `80` for the public website.
- Allow SSH on port `22` only from the administrator's current public IPv4 address with a `/32` source.
- Do not open SSH to `0.0.0.0/0`.
- Do not use a private LAN address such as `192.168.x.x` as the SSH source.

Find the public IPv4 address from the computer that will connect:

```powershell
curl.exe -4 ifconfig.me
```

## SSH

Connect with a private key stored outside the repository:

```bash
chmod 400 /path/to/key.pem
ssh -i /path/to/key.pem ubuntu@YOUR_PUBLIC_IP
```

Before disabling password login, keep the current SSH session open and test key login in a second terminal.

Verify the effective SSH configuration:

```bash
sudo sshd -t
sudo sshd -T | grep -E 'permitrootlogin|passwordauthentication|pubkeyauthentication'
```

Expected values include:

```text
permitrootlogin no
passwordauthentication no
pubkeyauthentication yes
```

## UFW

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw enable
sudo ufw status verbose
```

## Automatic security updates

```bash
sudo apt update
sudo apt install -y unattended-upgrades
sudo systemctl enable --now unattended-upgrades
systemctl status unattended-upgrades --no-pager
```

## Docker and Nginx

```bash
docker ps
curl -I http://localhost
curl http://localhost/health.txt
docker logs portfolio --tail 50
```

Expected results:

- The `portfolio` container is running from `mysite:1.0`.
- Nginx returns `HTTP/1.1 200 OK`.
- The health endpoint returns `OK`.

## Logs

```bash
sudo journalctl -u ssh --since today --no-pager
sudo grep 'Failed password' /var/log/auth.log | tail -20
```

Review logs without publishing private addresses or account details.
