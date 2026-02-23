#include <iostream>
#include "robot.h" //if it is underlined use: "libfairino/robot.h"

int main() {
    FRRobot robot;

    int result = robot.RPC("192.168.58.2"); //use the IP address of your Docker container (check with ifconfig in Ubuntu terminal)

    if (result == 0) {
        std::cout << "Connected successfully!" << std::endl;

        char version[64];
        robot.GetSDKVersion(version);
        std::cout << "SDK Version: " << version << std::endl;
    }
    else {
        std::cerr << "Connection failed. Error code: " << result << std::endl;
    }

    return 0;
}