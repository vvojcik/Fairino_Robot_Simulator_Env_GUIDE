using fairino;
using System;

class Program
{
    static void Main()
    {
        Robot robot = new Robot();

        int res = robot.RPC("192.168.58.2"); //use the IP address of your Docker container (check with ifconfig in Ubuntu terminal)

        if (res == 0)
        {
            Console.WriteLine("Connected successfully!");

            string version = "";
            robot.GetSDKVersion(ref version);
            Console.WriteLine($"SDK Version: {version}");
        }
        else
        {
            Console.WriteLine($"Connection failed. Error code: {res}");
        }
    }
}