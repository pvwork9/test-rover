import rclpy
from rclpy.node import Node
from std_msgs.msg import String


class Listener(Node):
    def __init__(self):
        super().__init__('listener')
        self.sub = self.create_subscription(String, 'test', self.receive, 10)

    def receive(self, msg):
        print(msg.data)


rclpy.init()
rclpy.spin(Listener())