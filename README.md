# FAIRINO Robot Simulator: Deployment, Troubleshooting & SDK Integration

This repository provides a comprehensive guide for deploying the FAIRINO Robot Simulator using Docker on a Linux environment. It covers resolving common deployment bottlenecks (such as port collisions and hardcoded IP dependencies) and provides starter clients for C++, C#, and Python using the official FAIRINO SDKs.

## 1. Prerequisites & Image Installation

The simulator relies on Docker. Verify your Docker engine status before proceeding:

```bash
sudo systemctl start docker
sudo systemctl enable docker
sudo systemctl status docker # Ensure status is active/running
```

Navigate to your simulator files directory and load the Docker image into your system:

```bash
# Example path: /home/user/Downloads/FAIRINOSimMachine
sudo docker load -i FAIRINOSimMachine.tar
sudo docker images # Verify the image is successfully loaded
```

## 2. Environment Cleanup & Port Collision Mitigation

If you are running the simulator for the nth time, remove any residual containers:

```bash
sudo docker rm -f fairino_sim 2>/dev/null
```

> **Crucial Step:** The simulator attempts to initialize its own web server on port 80. If your host machine runs services like Apache or Nginx, this will cause a critical port conflict. Use the following commands to clean up the environment and prevent conflicts:

```bash
sudo killall -9 FRController 2>/dev/null
sudo killall -9 httpd 2>/dev/null
sudo systemctl stop apache2 2>/dev/null
sudo docker network prune -f
```

## 3. Container Deployment

The container must be run in `--net=host` mode. This prevents port forwarding issues and gives the container direct access to the host's network interfaces.

More importantly, the robot's Hardware Abstraction Layer (HAL) relies on shared memory for real-time communication. Failing to configure this properly will result in the `HAL real-time bus terminated` error:

![HAL real-time bus terminated error](images/1.png)

Deploy the container using the following command:

```bash
sudo docker run -dit \
  --name fairino_sim \
  --net=host \
  --ipc=host \
  --privileged \
  fairino_simmachine:v3.9.2
```

## 4. Resolving Hardcoded IP Dependencies

> **Known Issue:** The `FRController` binary contains a hardcoded dependency on the IP address `192.168.58.2`. Because the container runs in host mode, Docker does not automatically assign this IP upon restart.

If you skip this step, the simulator might boot, but it will fail to open the XMLRPC control ports (`20001`). You will also notice UI corruption on port `8080` or `8083`:

![UI corruption on port 8083](images/2.png)

![UI corruption on port 8080](images/3.png)

**Solution:** Manually bind this IP to your host's loopback interface and correct the routing table:

```bash
sudo ip addr add 192.168.58.2/24 dev lo 2>/dev/null
sudo ip route del default via 192.168.58.1 2>/dev/null
```

## 5. Manual Controller Initialization

Due to container directory structure discrepancies, the controller binary might not execute automatically. You can locate it using:

```bash
sudo docker exec -it fairino_sim find / -name "FRController"
```

*(Typically found in `/usr/local/bin/FRController`)*

Execute the controller process manually inside the container:

```bash
sudo docker exec -it fairino_sim /usr/local/bin/FRController
```

> **WARNING:** Do not close this terminal session. Terminating this process will kill the robot controller!

A successful initialization will output `Rblog init success` and `toolBoxin: 6275` logs:

![Successful FRController initialization](images/4.png)

## 6. Verification & Remote Control Setup

1. **Web UI Access:** Open a browser and navigate to `http://192.168.58.2:8080` (or the IP of your host machine).

2. **Enable Remote Mode:** In the simulator settings, enable **REMOTE MODE**. *(Note: Standard robot commands like 'servo on' are restricted in the web UI until Remote Mode is active.)*

3. **Verify Processes and Ports:** Check if the robot processes are running:

```bash
sudo docker exec -it fairino_sim ps aux
```

Verify listening ports inside the container (expecting port `20001` for control and `80`/`8080` for web):

```bash
sudo docker exec -it fairino_sim ss -tulpn
```

**Windows Client Troubleshooting:** If a Windows client cannot see the robot, ensure traffic is routed correctly:

```bash
# Monitor packets on port 20001
sudo tcpdump -i any host 192.168.10.x and port 20001

# Temporarily disable firewall for testing
sudo ufw disable
```

**Safe Shutdown:**

```bash
sudo docker stop fairino_sim
```

## 7. Automation: One-Click Setup Script

To streamline the entire process, you can use the provided bash script which handles cleanup, deployment, network routing, and controller execution automatically.

**File:** `scripts/start_sim.sh`

```bash
#!/bin/bash

echo "Starting environment setup..."

# Clean up old processes and containers
sudo docker rm -f fairino_sim 2>/dev/null
sudo killall -9 FRController 2>/dev/null
sudo killall -9 httpd 2>/dev/null
sudo systemctl stop apache2 2>/dev/null
sudo docker network prune -f

echo "Starting Docker container..."
sudo docker run -dit --name fairino_sim --net=host --ipc=host --privileged fairino_simmachine:v3.9.2

# Network configuration (short pause to let the container spin up)
sleep 1
sudo ip addr add 192.168.58.2/24 dev lo 2>/dev/null
sudo ip route del default via 192.168.58.1 2>/dev/null

echo "Connecting to FRController... Terminal will remain open."

# Final command - executes interactively inside the container
sudo docker exec -it fairino_sim /usr/local/bin/FRController

# Cleanup after work is done
echo "Process finished. Press Enter to stop the container and close the terminal."
read

echo "Stopping fairino_sim container..."
sudo docker stop fairino_sim

echo "Done."
```

## 8. Official SDK Integration

This repository also contains starter templates for communicating with the simulator via the official SDKs (check the `src/` directory).

**Official SDK Repositories:**
- [FAIRINO C++ SDK](https://github.com/FAIR-INNOVATION/fairino-cpp-sdk)
- [FAIRINO C# SDK](https://github.com/FAIR-INNOVATION/fairino-csharp-sdk)
- [FAIRINO Python SDK](https://github.com/FAIR-INNOVATION/fairino-python-sdk)
