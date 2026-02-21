from Robot import RPC

# Adres IP robota
robot_ip = "192.168.58.2" #instead of this ip use the one you have in your docker container (check with ifconfig in ubuntu terminal)

robot = RPC(robot_ip)

version = robot.GetSDKVersion()
print(f"SDK Version: {version}")