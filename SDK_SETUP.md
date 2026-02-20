# FAIRINO SDK Integration Guide

This document provides technical instructions for integrating the official FAIRINO SDKs with the simulator environment. It focuses on manual linking of binary modules for Windows 11.

## 1. Python SDK (Manual Binary Integration)

To bypass installation errors related to Cython or build isolation, use the pre-compiled binary modules.

### Required Files

* **`Robot.py`**: The main Python wrapper interface.
* **`Robot.cp311-win_amd64.pyd`**: The compiled C extension for Python 3.11.

### Setup

1. Copy both files into your `src/python_client/` directory.
2. Use the following code pattern to initialize the connection:

```python
from Robot import Robot

robot_ip = "192.168.58.2"  # Default simulator IP
robot = Robot()
res = robot.RPC(robot_ip)  # Connect via XMLRPC port 20001

if res == 0:
    print("Connected successfully!")
```

## 2. C# SDK (.NET Framework 4.8.1+)

C# integration requires manual referencing of managed DLLs and their underlying dependencies.

### Required Libraries

* **`libfairino.dll`**: The primary SDK library.
* **`CookComputing.XmlRpcV2.dll`**: Mandatory dependency for XMLRPC communication.

### Setup in Visual Studio

1. In Solution Explorer, right-click **Dependencies** → **Add Project Reference** → **Browse**.
2. Select **both** `libfairino.dll` and `CookComputing.XmlRpcV2.dll`.
3. Set **Copy Local** to `True` for both files in the Properties window.
4. Set the project target architecture to **x64**.

### Implementation

```csharp
using FAIRINO;

Robot robot = new Robot();
int res = robot.RPC("192.168.58.2"); // Port 20001
```

## 3. C++ SDK (Visual Studio 2022 / C++20)

Native integration requires setting up correct search paths for the compiler and linker.

### Required Files

| Type | File | Location |
|------|------|----------|
| Headers | `robot.h`, `robot_types.h` | `...\windows\libfairino\include` |
| Static library | `fairino.lib` | `...\windows\libfairino\lib\vs2022 x86-64\Release` |
| Dynamic library | `fairino.dll` | Same directory as your `.exe` |

### Setup in Visual Studio

1. **Platform**: Set the active solution platform to **x64**.
2. **Language Standard**: Project Properties → General → C++ Language Standard → **ISO C++20 Standard** (`/std:c++20`).
3. **Headers**: C/C++ → General → Additional Include Directories:
   ```
   $(SDK_PATH)\windows\libfairino\include
   ```
4. **Libraries**: Linker → General → Additional Library Directories:
   ```
   $(SDK_PATH)\windows\libfairino\lib\vs2022 x86-64\Release
   ```
5. **Linking**: Linker → Input → Additional Dependencies — prepend the following to the existing list:
   ```
   fairino.lib;
   ```

### Implementation

```cpp
#include <iostream>
#include "robot.h"

int main() {
    FRRobot robot;
    int res = robot.RPC("192.168.58.2"); // Returns 0 on success

    if (res == 0) {
        std::cout << "Connected to FAIRINO simulator!" << std::endl;
    }
    return 0;
}
```

## 4. Environment Connectivity Troubleshooting

Regardless of the SDK used, ensure the host machine is configured to communicate with the Docker container:

* **IP Routing**: The IP `192.168.58.2` must be bound to the host's loopback or network interface.
* **Firewall**: Port `20001` must be open for XMLRPC traffic.
* **Service State**: The `FRController` process must be running inside the container to respond to RPC calls.
* **HAL Error**: If `"HAL real-time bus terminated"` occurs, ensure the container was started with `--ipc=host`.