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