# Zammad — One-Click Installation

A Bash installation script for deploying **Zammad Helpdesk** with Elasticsearch and NGINX on an Ubuntu server.

## Overview

Zammad is an open-source customer support and ticketing platform. This repository provides an automated installation script that installs the required packages, enables services, and configures NGINX as a reverse proxy.

### Features

- Automated APT package updates and dependency installation
- Elasticsearch repository configuration and installation
- Zammad package installation
- Automatic service enablement and startup
- NGINX reverse-proxy configuration
- Web access through the server's IP address or a configured hostname

## Architecture

```text
                 Users / Web Browser
                         |
                         v
                    HTTP :80
                         |
                         v
                       NGINX
                         |
                         v
                  Zammad :3000
                         |
              +----------+----------+
              |                     |
              v                     v
         PostgreSQL             Elasticsearch
         Database               Search Service
```

*Note: This is a conceptual architecture. The installer does not explicitly configure every component shown above; Zammad's package installation manages its application dependencies.*

## Requirements

- An Ubuntu server compatible with the selected Zammad package version
- Root or `sudo` privileges
- A stable internet connection
- At least 4 GB RAM recommended as a starting point
- Sufficient disk space for application data, tickets, attachments, logs, and search indexes
- Ports 80 and 443 available if hosting the application publicly

For production deployments, use an operating-system release supported by the current Zammad documentation and verify Elasticsearch compatibility before installing.

## Installation

### 1. Clone the repository

```bash
sudo apt update
sudo apt install -y git
git clone https://github.com/redhatmurali/Zammad.git
cd Zammad
```

### 2. Review the installation script

```bash
less install.sh
```

The current script performs system upgrades and changes package repositories, services, and NGINX configuration. Review these operations before running it, particularly on an existing server.

### 3. Run the installer

```bash
chmod +x install.sh
sudo ./install.sh
```

The script is designed to run without interactive installation prompts. Package installation can still fail if repositories, dependencies, or network access are unavailable.

### 4. Access Zammad

After installation, open the following address in your browser:

```text
http://YOUR_SERVER_IP/
```

Replace `YOUR_SERVER_IP` with your server's actual public or private IP address.

If the page does not load, follow the troubleshooting steps below. Do not assume the installation succeeded solely because the script reached its final message.

## Services and Ports

| Component | Port | Purpose |
|---|---:|---|
| NGINX | 80 | HTTP web access |
| Zammad application | 3000 | Application server, as assumed by the installer |
| Zammad WebSocket server | 6042 | Real-time communication |
| Elasticsearch | 9200 | Search service; keep access restricted |

The installer configures NGINX to proxy requests to `127.0.0.1:3000`. Verify that this matches the installed Zammad configuration. The script does not configure HTTPS.

## Verification

Check the status of the main services:

```bash
sudo systemctl status nginx --no-pager
sudo systemctl status zammad --no-pager
sudo systemctl status elasticsearch --no-pager
```

Check listening ports:

```bash
sudo ss -lntp | grep -E ':(80|443|3000|6042|9200)\b'
```

Validate the NGINX configuration:

```bash
sudo nginx -t
```

Inspect recent logs if a service fails:

```bash
sudo journalctl -u nginx -n 100 --no-pager
sudo journalctl -u zammad -n 100 --no-pager
sudo journalctl -u elasticsearch -n 100 --no-pager
```

## Troubleshooting

### The website does not open

1. Confirm that NGINX and Zammad are running.
2. Verify that the server firewall permits the required web traffic.
3. Confirm that NGINX can reach the configured application port.
4. Check NGINX and Zammad logs for errors.

### Elasticsearch fails to start

Check its service logs:

```bash
sudo journalctl -u elasticsearch -n 100 --no-pager
```

Review the installed Elasticsearch version and its compatibility with your Zammad release. The current script adds the Elasticsearch 7.x APT repository, which may not be suitable for newer Zammad releases.

### NGINX reports a configuration error

```bash
sudo nginx -t
```

Review `/etc/nginx/sites-available/zammad.conf` and verify the proxy destination. The installer uses `server_name _;`, which is a catch-all configuration rather than a dedicated domain configuration.

### The setup wizard does not appear

Verify that the Zammad application and its required database and supporting services are healthy. Consult the official Zammad troubleshooting documentation before changing service settings.

## Production Security

**Do not expose this installation to the public internet without completing the security configuration.**

Before production use:

- Configure a domain name and DNS records.
- Enable HTTPS with a valid TLS certificate.
- Restrict access to internal service ports, including Elasticsearch.
- Verify authentication, administrator access, backups, and recovery procedures.
- Review package versions and repository signing configuration.
- Test installation and upgrades on a clean staging server.
- Avoid running automatic system upgrades on production servers without a maintenance plan.

The current installer configures HTTP on port 80 only. HTTPS is not configured automatically.

## Official Documentation

- [Zammad Documentation](https://docs.zammad.org/en/latest/)
- [Zammad Installation Requirements](https://docs.zammad.org/en/latest/prerequisites/software.html)
- [Configure NGINX and HTTPS](https://docs.zammad.org/en/latest/getting-started/configure-webserver.html)
- [Official Zammad GitHub Repository](https://github.com/zammad/zammad)

## Disclaimer

This repository is provided as an installation aid. Review and test the script before running it on any server. Installation success depends on operating-system compatibility, package availability, network connectivity, and correct service configuration.

Always maintain a verified backup before making changes to an existing production server.

## License

Add a `LICENSE` file to specify the license under which this installation script may be used and redistributed.
