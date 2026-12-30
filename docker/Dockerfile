# Part 1: the base. Ubuntu 26.04 with ROS 2 Lyrical and its desktop tools (RViz).
FROM osrf/ros:lyrical-desktop

# Part 2: Gazebo Jetty with its ROS 2 bridge, the graphics drivers, and glxinfo to check them.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        libgl1-mesa-dri \
        mesa-utils \
        ros-lyrical-ros-gz \
    && rm -rf /var/lib/apt/lists/*

# Part 3: run as "ubuntu" (ID 1000, already in the base image), not as root.
# This matches the laptop user, so windows open and shared files stay editable.
USER ubuntu

# Part 4: load ROS 2 in every new terminal, and start in the shared project folder.
RUN echo 'source /opt/ros/lyrical/setup.bash' >> /home/ubuntu/.bashrc
WORKDIR /workspace
