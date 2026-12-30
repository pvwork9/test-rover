import rclpy
from rclpy.node import Node
from std_msgs.msg import String


class Talker(Node):
    def __init__(self):
        super().__init__('talker')
        self.count = 0
        self.pub = self.create_publisher(String, 'test', 10)
        self.timer = self.create_timer(1.0, self.send)

    def send(self):
        msg = String()
        msg.data = f'hi rover {self.count}'
        self.pub.publish(msg)
        self.count += 1


rclpy.init()
rclpy.spin(Talker())