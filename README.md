# Server Health Monitoring Toolkit

A state-aware Bash-based server health monitoring tool that checks disk, memory, CPU, and critical services.  

It sends real-time Discord webhook alerts when issues are detected and automatically sends recovery notifications when the system returns to a healthy state.  

The project uses secure secret management via environment variables and supports cron-based automation.

---

## Features

- Disk usage monitoring
- Memory usage monitoring
- CPU usage monitoring
- Service health checks
- Rate-limited alerting (no repeated spam)
- Automatic recovery notifications
- Discord webhook integration
- Secure secret handling via `.env`
- Cron-compatible execution

---

## Requirements

- Bash (Linux environment)
- `curl`
- `jq`
- `systemctl` (systemd-based systems)

---

## Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/your-username/server-health-toolkit.git
   cd server-health-toolkit
    ```
---

```bash
chmod +x server_health.sh
```
---

## Configuration

1. Create a `.env` file in the project directory:

   ```bash
   cp .env.example .env
    ```

2. Edit .env and add your Discord webhook URL

    WEBHOOK_URL=https://discord.com/api/webhooks/your_webhook_here

3. Ensure .env is not committed (already handled in .gitignore).

## Usage

Run the script manually:

```bash
./server_health.sh
```

## Cron Automation

- edit crontab 
- crontab -e

- Example cron job (runs every 5 minutes):

- add below in crontab
    */5 * * * * /full/path/to/server_health.sh >> /var/log/server_health.log 2>&1

## Example Alert

🚨 SERVER ALERT  
Host: my-server  
Disk: 92%  
Memory: 85%  
CPU: 88%  
Time: 2026-02-28 16:23:52  

## Example Recovery

✅ SERVER RECOVERED  
Host: my-server  
Time: 2026-02-28 16:26:21  

