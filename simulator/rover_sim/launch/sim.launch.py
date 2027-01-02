"""Starts Gazebo and the bridge to ROS 2 together."""
from pathlib import Path

from launch import LaunchDescription
from launch.actions import ExecuteProcess, Shutdown
from launch_ros.actions import Node

ROVER_SIM = Path(__file__).resolve().parent.parent


def generate_launch_description():
    gazebo = ExecuteProcess(
        cmd=['gz', 'sim', str(ROVER_SIM / 'worlds' / 'flat.sdf')],
        output='screen',
        on_exit=Shutdown(),  # closing the Gazebo window stops everything
    )
    bridge = Node(
        package='ros_gz_bridge',
        executable='parameter_bridge',
        parameters=[{'config_file': str(ROVER_SIM / 'config' / 'bridge.yaml')}],
        output='screen',
    )
    return LaunchDescription([gazebo, bridge])
