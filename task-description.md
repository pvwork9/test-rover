# Test task: build a rover that follows a person

## Goal

Build a simulated four-wheel rover that follows one person, the operator, as they walk. Start from an empty repository. No hardware is needed.

## What the rover must do

- Start or stop following when the operator presses F. When following starts, the operator is the person nearest the middle of the camera picture.
- Stay 5 m behind the operator, at their speed (up to 2 m/s), along the path they walked.
- Stand still when the operator stops, and never reverse while following.
- Follow only the operator, even if another person is nearby or something briefly hides the operator from the camera.
- Go round obstacles. If there is no way round, stop.
- Stop and show a message if it loses the operator for 3 s.
- Give control to the keyboard at once when a drive key (W A S D) is pressed. SPACE stops the rover.

## Components

| Component | What it does | Source |
| --- | --- | --- |
| ROS 2 Lyrical (Ubuntu 26.04) | Connects all the parts | Ready-made |
| Gazebo Jetty | Simulates the world, rover, people and sensors | Ready-made |
| Stereo camera | Sees people and obstacles | Gazebo sensor |
| YOLO26n and OpenCV | Find people in the picture and measure their distance | Ready-made |
| robot_localization | Estimates the rover's own position | Ready-made |
| Nav2 | Drives along the path and round obstacles | Ready-made |
| Follower node | Tracks the operator (Kalman filter), records their path, keeps the distance | Write |
| Safety node | Chooses keyboard, follower or stop; the only part that drives the wheels | Write |
| Console | Reads the keys and shows the status | Write |

The rover must rely on its sensors. It may not read true positions from Gazebo; only the test may.

## Done when

An automatic test walks the operator 80 m on flat ground at 1.2 m/s, with three turns and one 10 s stop. On the way there is an obstacle to go round, a tree that hides the operator for about 2 s, and a second person beside the path. The test passes when the rover:

- [ ] finishes the route without touching anything
- [ ] is 3 to 7 m behind the operator for at least 90% of the walking time
- [ ] never follows the second person
- [ ] stands still while the operator stands
- [ ] stops when it loses the operator, and when SPACE is pressed

## Hand in

A Git repository with a README, one command to start the simulation, one command to run the test, and a 2-minute video.