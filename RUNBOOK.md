# Incident Response Runbook — Client Timesheet App

This runbook provides step-by-step procedures for diagnosing and resolving common failure modes in the Client Timesheet application.

## Table of Contents

- [Architecture Overview](#architecture-overview)
- [Accessing the Environment](#accessing-the-environment)
- [Failure Modes](#failure-modes)
  - [FM-1: Application Health Check Failing](#fm-1-application-health-check-failing)
  - [FM-2: Docker Container Crash / Restart Loop](#fm-2-docker-container-crash--restart-loop)
  - [FM-3: SQLite Database Issues](#fm-3-sqlite-database-issues)
  - [FM-4: EBS Volume Full / Disk Space Exhaustion](#fm-4-ebs-volume-full--disk-space-exhaustion)
  - [FM-5: EC2 Instance Unreachable](#fm-5-ec2-instance-unreachable)
  - [FM-6: Out of Memory (OOM) on EC2](#fm-6-out-of-memory-oom-on-ec2)
  - [FM-7: ECR Image Pull Failure](#fm-7-ecr-image-pull-failure)
  - [FM-8: Deployment Failure via SSM](#fm-8-deployment-failure-via-ssm)
  - [FM-9: API Rate Limiting (429 Errors)](#fm-9-api-rate-limiting-429-errors)
  - [FM-10: JWT Authentication Errors](#fm-10-jwt-authentication-errors)
  - [FM-11: DynamoDB Throttling (Serverless Stack)](#fm-11-dynamodb-throttling-serverless-stack)
  - [FM-12: Lambda Timeout / Cold Start (Serverless Stack)](#fm-12-lambda-timeout--cold-start-serverless-stack)
  - [FM-13: Elastic IP Detached](#fm-13-elastic-ip-detached)
  - [FM-14: Docker Daemon Failure](#fm-14-docker-daemon-failure)
  - [FM-15: Terraform State Lock Stuck](#fm-15-terraform-state-lock-stuck)
- [Post-Incident Checklist](#post-incident-checklist)

---

## Architecture Overview

| Component          | Details                                                       |
|--------------------|---------------------------------------------------------------|
| Compute            | EC2 t3.micro (1 vCPU, 1 GB RAM) running Docker               |
| Container          | Node 20 Alpine, Express.js backend + React SPA                |
| Database           | SQLite on EBS gp3 volume at `/app/data/timesheet.db`         |
| Networking         | Elastic IP, Security Group (ports 80/443), no SSH             |
| Access             | AWS SSM Session Manager                                       |
| Image Registry     | Amazon ECR                                                    |
| Deployment         | GitHub Actions → ECR push → SSM Run Command                  |
| Serverless (alt)   | Lambda + API Gateway + DynamoDB + S3 static frontend          |
| State Management   | Terraform with S3 backend + DynamoDB locking                  |
| Health Endpoint    | `GET /health` → `{ "status": "OK", "timestamp": "..." }`    |

---

## Accessing the Environment

### Via SSM Session Manager (primary method)

```bash
# Find the instance ID
INSTANCE_ID=$(aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=client-timesheet-app" \
            "Name=instance-state-name,Values=running" \
  --query 'Reservations[0].Instances[0].InstanceId' \
  --output text --region us-east-1)

# Start a session
aws ssm start-session --target "$INSTANCE_ID" --region us-east-1
```

### Via AWS Console

EC2 → Instances → select `client-timesheet-app` → Connect → Session Manager

---

## Failure Modes

### FM-1: Application Health Check Failing

**Symptoms:** `GET /health` returns non-200 or times out. CD pipeline health-check step fails.

**Severity:** P1 if the application is completely down; P2 if intermittent.

**Diagnosis:**

```bash
# 1. Check if the container is running
docker ps -a --filter name=client-timesheet-app

# 2. Check container logs
docker logs --tail 100 client-timesheet-app

# 3. Test health endpoint from inside the host
curl -s -o /dev/null -w "%{http_code}" http://localhost/health

# 4. Check Docker's built-in health status
docker inspect --format='{{json .State.Health}}' client-timesheet-app | python3 -m json.tool
```

**Resolution:**

1. If the container is stopped, restart it:
   ```bash
   sudo /opt/app/deploy.sh
   ```
2. If the container is in a restart loop, check logs for the root cause (see FM-2).
3. If the host itself is unreachable, see FM-5.

---

### FM-2: Docker Container Crash / Restart Loop

**Symptoms:** `docker ps` shows the container restarting repeatedly. Logs show `SIGTERM` / `SIGKILL` or unhandled exceptions.

**Severity:** P1

**Diagnosis:**

```bash
# Check restart count and current state
docker inspect --format='{{.RestartCount}} restarts, status={{.State.Status}}' client-timesheet-app

# Tail recent logs
docker logs --tail 200 --timestamps client-timesheet-app

# Check OOM kills in kernel log
sudo dmesg | grep -i "oom\|killed process" | tail -20
```

**Resolution:**

1. **Unhandled exception in app code:** Review the stack trace in logs. If the issue is in a recent deployment, roll back:
   ```bash
   # List available images
   docker images

   # Run the previous image tag
   docker stop client-timesheet-app && docker rm client-timesheet-app
   docker run -d --name client-timesheet-app --restart unless-stopped \
     -p 80:3001 -v /opt/app/data:/app/data \
     -e NODE_ENV=production -e PORT=3001 -e DATABASE_PATH=/app/data/timesheet.db \
     <ECR_REPO>:<previous-tag>
   ```
2. **OOM killed:** See FM-6.
3. **Database initialization failure:** See FM-3.

---

### FM-3: SQLite Database Issues

**Symptoms:** API calls return 500 errors. Logs show `SQLITE_BUSY`, `SQLITE_CORRUPT`, `SQLITE_CANTOPEN`, or `SQLITE_FULL`.

**Severity:** P1 if data loss or complete write failure; P2 if intermittent locks.

**Diagnosis:**

```bash
# Check if the database file exists and is accessible
docker exec client-timesheet-app ls -la /app/data/timesheet.db

# Check file size
docker exec client-timesheet-app du -sh /app/data/timesheet.db

# Test database integrity from the host
sqlite3 /opt/app/data/timesheet.db "PRAGMA integrity_check;"

# Check disk space on the EBS volume
df -h /opt/app/data
```

**Resolution:**

| Error               | Action                                                                                        |
|---------------------|-----------------------------------------------------------------------------------------------|
| `SQLITE_BUSY`       | Likely concurrent writes. Restart the container to release locks.                             |
| `SQLITE_CANTOPEN`   | Check file permissions: `ls -la /opt/app/data/`. Ensure UID 1001 owns the file.              |
| `SQLITE_CORRUPT`    | Restore from the most recent EBS snapshot. See *Recovery from EBS Snapshot* below.            |
| `SQLITE_FULL`       | Disk is full. See FM-4.                                                                       |

**Recovery from EBS Snapshot:**

```bash
# 1. Stop the container
docker stop client-timesheet-app

# 2. Create a snapshot of the current volume (for forensics)
VOLUME_ID=$(aws ec2 describe-instances --instance-ids "$INSTANCE_ID" \
  --query 'Reservations[0].Instances[0].BlockDeviceMappings[0].Ebs.VolumeId' --output text)
aws ec2 create-snapshot --volume-id "$VOLUME_ID" --description "Pre-recovery snapshot"

# 3. Restore the database file from the last known-good backup or snapshot
# (Procedure depends on your backup strategy)

# 4. Restart the container
sudo /opt/app/deploy.sh
```

---

### FM-4: EBS Volume Full / Disk Space Exhaustion

**Symptoms:** Application writes fail. Docker logs show disk-related errors. `df` shows volume at 100%.

**Severity:** P1

**Diagnosis:**

```bash
df -h
du -sh /opt/app/data/*
du -sh /var/lib/docker/*
docker system df
```

**Resolution:**

1. **Prune unused Docker resources:**
   ```bash
   docker system prune -af
   docker volume prune -f
   ```
2. **Clean up old log files:**
   ```bash
   sudo truncate -s 0 /var/log/user-data.log
   sudo journalctl --vacuum-size=50M
   ```
3. **If the volume is genuinely too small**, resize the EBS volume:
   ```bash
   # From your local machine (not the instance)
   aws ec2 modify-volume --volume-id "$VOLUME_ID" --size 30 --region us-east-1

   # Then on the instance, extend the filesystem
   sudo growpart /dev/xvda 1
   sudo xfs_growfs /
   ```
4. Update `root_block_device.volume_size` in `terraform/infrastructure/main.tf` to match.

---

### FM-5: EC2 Instance Unreachable

**Symptoms:** Cannot reach the Elastic IP on port 80. SSM session fails to connect.

**Severity:** P1

**Diagnosis:**

```bash
# Check instance state
aws ec2 describe-instance-status --instance-ids "$INSTANCE_ID" --region us-east-1

# Check system and instance status checks
aws ec2 describe-instance-status --instance-ids "$INSTANCE_ID" \
  --query 'InstanceStatuses[0].[SystemStatus.Status, InstanceStatus.Status]' --output text

# Verify the Elastic IP is associated
aws ec2 describe-addresses --filters "Name=instance-id,Values=$INSTANCE_ID" --region us-east-1

# Check security group rules
aws ec2 describe-security-groups --filters "Name=group-name,Values=client-timesheet-app-sg" \
  --query 'SecurityGroups[0].IpPermissions' --region us-east-1
```

**Resolution:**

1. **Instance stopped:** Start it via the console or CLI:
   ```bash
   aws ec2 start-instances --instance-ids "$INSTANCE_ID" --region us-east-1
   ```
2. **Instance terminated:** Re-run `terraform apply` in `terraform/infrastructure/` to recreate.
3. **Status check failed:** Reboot the instance:
   ```bash
   aws ec2 reboot-instances --instance-ids "$INSTANCE_ID" --region us-east-1
   ```
4. **Elastic IP detached:** See FM-13.

---

### FM-6: Out of Memory (OOM) on EC2

**Symptoms:** Container killed by the kernel. `dmesg` shows OOM killer invocations. The t3.micro instance has only 1 GB RAM.

**Severity:** P2

**Diagnosis:**

```bash
# Check OOM events
sudo dmesg | grep -i "oom\|killed process"

# Check current memory usage
free -m
docker stats --no-stream client-timesheet-app
```

**Resolution:**

1. **Immediate:** Restart the container:
   ```bash
   docker restart client-timesheet-app
   ```
2. **Set a memory limit** on the container to prevent it from consuming all host memory:
   ```bash
   docker update --memory 512m --memory-swap 512m client-timesheet-app
   ```
3. **Long-term:** If OOM recurs, consider upgrading the instance type in `terraform/infrastructure/variables.tf` (change `instance_type` default to `t3.small`).

---

### FM-7: ECR Image Pull Failure

**Symptoms:** Deployment fails with "image not found" or authentication errors when pulling from ECR.

**Severity:** P2

**Diagnosis:**

```bash
# Test ECR authentication
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <ECR_REPO_URL>

# List available images
aws ecr list-images --repository-name client-timesheet-app --region us-east-1

# Check IAM role permissions
aws sts get-caller-identity
```

**Resolution:**

1. **Auth expired:** Re-authenticate with ECR (the deploy script does this automatically).
2. **Image tag missing:** Verify the `latest` tag exists in ECR. If not, re-run the CI/CD pipeline.
3. **IAM permissions:** Verify the EC2 instance profile has `ecr:BatchGetImage` and `ecr:GetDownloadUrlForLayer` on the repository ARN.

---

### FM-8: Deployment Failure via SSM

**Symptoms:** GitHub Actions deploy step fails. SSM `SendCommand` returns an error or times out.

**Severity:** P2

**Diagnosis:**

```bash
# Check SSM agent status on the instance
sudo systemctl status amazon-ssm-agent

# Check recent SSM command history
aws ssm list-command-invocations --instance-id "$INSTANCE_ID" \
  --query 'CommandInvocations[-3:].[Status,RequestedDateTime,CommandId]' --output table --region us-east-1

# Get detailed output for a specific command
aws ssm get-command-invocation --command-id "<COMMAND_ID>" --instance-id "$INSTANCE_ID" --region us-east-1
```

**Resolution:**

1. **SSM agent not running:** Restart it:
   ```bash
   sudo systemctl restart amazon-ssm-agent
   ```
2. **IAM issues:** Ensure the EC2 instance profile has `AmazonSSMManagedInstanceCore` attached.
3. **Deploy script error:** SSH in via SSM and run `/opt/app/deploy.sh` manually to see the output.

---

### FM-9: API Rate Limiting (429 Errors)

**Symptoms:** Users see 429 Too Many Requests. Legitimate traffic is being blocked.

**Severity:** P3

**Diagnosis:**

```bash
# Check current rate limit config in server.js
# Default: 100 requests per 15-minute window per IP
docker logs client-timesheet-app | grep -i "rate"
```

**Resolution:**

1. **If legitimate traffic exceeds the limit**, increase the rate limit in `docker/overrides/server.js`:
   ```javascript
   const limiter = rateLimit({
     windowMs: 15 * 60 * 1000,
     max: 500  // increased from 100
   });
   ```
2. **If it's abuse**, the rate limiter is working as intended. Consider adding IP-based blocking at the security group level.

---

### FM-10: JWT Authentication Errors

**Symptoms:** Users get 401 Unauthorized on protected endpoints. Login succeeds but subsequent requests fail.

**Severity:** P2

**Diagnosis:**

```bash
# Check if JWT_SECRET is set (Lambda stack)
aws lambda get-function-configuration --function-name client-timesheet-app-api \
  --query 'Environment.Variables.JWT_SECRET' --region us-east-1

# Check container environment
docker exec client-timesheet-app env | grep JWT
```

**Resolution:**

1. **Token expired:** Tokens expire after 24 hours. Users must re-login.
2. **Secret mismatch:** If the JWT_SECRET changed between deployments, all existing tokens become invalid. Users must re-login.
3. **Clock skew:** Verify the instance clock is synchronized:
   ```bash
   timedatectl status
   ```

---

### FM-11: DynamoDB Throttling (Serverless Stack)

**Symptoms:** Lambda returns 500 errors. CloudWatch logs show `ProvisionedThroughputExceededException`.

**Severity:** P2

**Diagnosis:**

```bash
# Check DynamoDB consumed capacity
aws cloudwatch get-metric-statistics --namespace AWS/DynamoDB \
  --metric-name ThrottledRequests --dimensions Name=TableName,Value=client-timesheet-app-users \
  --start-time "$(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S)" \
  --end-time "$(date -u +%Y-%m-%dT%H:%M:%S)" \
  --period 300 --statistics Sum --region us-east-1
```

**Resolution:**

1. Tables use `PAY_PER_REQUEST` (on-demand) billing, so throttling should be rare.
2. If sustained throttling occurs, check for runaway Scan operations or retry storms in application code.
3. Enable DynamoDB auto-scaling or switch to provisioned mode with higher limits if on-demand is insufficient.

---

### FM-12: Lambda Timeout / Cold Start (Serverless Stack)

**Symptoms:** API Gateway returns 504. CloudWatch shows `Task timed out after 30.00 seconds`.

**Severity:** P2

**Diagnosis:**

```bash
# Check Lambda invocation errors
aws cloudwatch get-metric-statistics --namespace AWS/Lambda \
  --metric-name Errors --dimensions Name=FunctionName,Value=client-timesheet-app-api \
  --start-time "$(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S)" \
  --end-time "$(date -u +%Y-%m-%dT%H:%M:%S)" \
  --period 300 --statistics Sum --region us-east-1

# Check recent logs
aws logs tail /aws/lambda/client-timesheet-app-api --since 1h --region us-east-1
```

**Resolution:**

1. **Timeout:** Increase `lambda_timeout` in `terraform/serverless/variables.tf` (default: 30s).
2. **Cold start latency:** Increase `lambda_memory_size` (more memory = faster CPU). Consider provisioned concurrency for consistent performance.
3. **Database connection issues:** Verify DynamoDB table names in the Lambda environment variables match the actual table names.

---

### FM-13: Elastic IP Detached

**Symptoms:** The application's public IP no longer resolves. `aws ec2 describe-addresses` shows the EIP is not associated.

**Severity:** P1

**Diagnosis:**

```bash
aws ec2 describe-addresses --filters "Name=tag:Name,Values=client-timesheet-app-eip" \
  --query 'Addresses[0].[PublicIp,InstanceId,AssociationId]' --output text --region us-east-1
```

**Resolution:**

1. **Re-associate manually:**
   ```bash
   ALLOCATION_ID=$(aws ec2 describe-addresses \
     --filters "Name=tag:Name,Values=client-timesheet-app-eip" \
     --query 'Addresses[0].AllocationId' --output text --region us-east-1)
   aws ec2 associate-address --instance-id "$INSTANCE_ID" --allocation-id "$ALLOCATION_ID" --region us-east-1
   ```
2. **Or run Terraform to reconcile:**
   ```bash
   cd terraform/infrastructure
   terraform apply
   ```

---

### FM-14: Docker Daemon Failure

**Symptoms:** All `docker` commands fail. Container is not running. `systemctl status docker` shows the daemon is down.

**Severity:** P1

**Diagnosis:**

```bash
sudo systemctl status docker
sudo journalctl -u docker --since "30 min ago"
```

**Resolution:**

```bash
# Restart Docker
sudo systemctl restart docker

# Verify it's running
sudo systemctl status docker

# The container should auto-restart (--restart unless-stopped)
# If not, re-deploy
sudo /opt/app/deploy.sh
```

---

### FM-15: Terraform State Lock Stuck

**Symptoms:** `terraform plan` or `terraform apply` fails with "Error acquiring the state lock".

**Severity:** P3

**Diagnosis:**

```bash
# The error message includes the lock ID
# Check the DynamoDB lock table
aws dynamodb scan --table-name client-timesheet-terraform-locks --region us-east-1
```

**Resolution:**

1. **If you are certain no other Terraform operation is running:**
   ```bash
   terraform force-unlock <LOCK_ID>
   ```
2. **If unsure**, wait for the other operation to complete or verify with your team.

---

## Post-Incident Checklist

- [ ] Root cause identified and documented
- [ ] Immediate fix applied and verified via health check
- [ ] Monitoring confirmed healthy for at least 15 minutes
- [ ] GitHub Issue created with the appropriate incident template (P1–P4)
- [ ] Timeline of events recorded in the issue
- [ ] If data loss occurred, scope of loss documented
- [ ] Preventive measures identified (e.g., alerts, backups, scaling)
- [ ] Runbook updated if a new failure mode was discovered
- [ ] Stakeholders notified of resolution
