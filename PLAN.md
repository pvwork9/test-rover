# Plan: a rover that follows a person

**Version 3, 30 December 2026.** This is a working document.

**The original task decides.** The notes from the call on 30 December are advice from a mentor. We use their ideas where they fit, and keep the bigger ones as extras.

## 1. How we work

You are an experienced web developer and new to robotics. We chose a **balanced sprint**: about 6 long days (10+ hours), plus 1 day in reserve. This is a rough estimate, not a promise.

- **You write** the three key parts: safety node, Kalman filter and path recording.
- **Claude writes** the rest and explains it.
- **Language:** explanations in English, difficult topics in Ukrainian. Code and README in English.

Every step follows the same loop:

1. **Idea.** What we need and why.
2. **Predict.** You say what you expect to happen.
3. **Build.** One small piece.
4. **Run and look.** We check the result with a tool, not by guessing.
5. **Explain back.** You explain it in your own words. If something is unclear, we stay there.
6. **Commit.** One small commit per working step.

## 2. Decisions

| Topic | Decision | Reason |
| --- | --- | --- |
| System | ROS 2 Lyrical, Ubuntu 26.04 and Gazebo Jetty, all in Docker | Required by the task. Your laptop stays on Ubuntu 22.04 |
| Camera | Stereo camera | Required by the task |
| Extra sensors | Wheel encoders and an IMU | Confirmed by the company |
| Position | robot_localization, without GPS and without a map | Only the position since the start is needed |
| Finding people | YOLO26n on the processor | Required by the task. The laptop has no NVIDIA card |
| Driving | Nav2 with its MPPI controller | It can go round obstacles |
| Our language | Python | Easier to learn than C++ |
| Clock | Simulation time everywhere | A slow laptop must not change the result |
| Repository | One, with simulator and rover code in separate folders | The task asks for one. The separation is the mentor's good idea |
| Keys and status | Our own console | Required by the task |
| ArduPilot and QGroundControl | Extra, after the test passes | Not in the task. See section 8 |

**Behaviour:**

| Question | Decision |
| --- | --- |
| After a drive key (W A S D)? | Following ends. Only F starts it again |
| Operator lost for 3 s, then seen again? | The rover stays stopped. Only F starts it again |
| SPACE? | Stops the rover and ends following |
| The operator stops while the rover is further than 5 m behind? | The rover stops too, and closes the gap later |
| Distance in the test? | Straight line between the rover's centre and the operator |
| One command for the test? | It runs three scenarios: the route, losing the operator, and SPACE |

## 3. The whole system

```text
   GAZEBO (virtual world: rover, people, tree, obstacle)
      |                                        ^
      | pictures, wheel turns, IMU             | wheel command (/cmd_vel)
      v                                        |
 +-----------+    +---------------+            |
 | Detector  |    | Localization  |            |
 | YOLO +    |    | "where am I?" |            |
 | stereo    |    +-------+-------+            |
 +-----+-----+            |                    |
       | people + distance| rover position     |
       v                  v                    |
 +--------------------------+                  |
 | Follower                 |                  |
 | who is the operator?     |                  |
 | where did they walk?     |                  |
 +------------+-------------+                  |
              | path + speed limit             |
              v                                |
 +--------------------------+   +--------------+--+
 | Nav2                     |-->| Safety node     |
 | drive it, avoid obstacles|   | picks ONE source|
 +--------------------------+   +--------------+--+
                                               ^
 +--------------------------+                  |
 | Console (F, WASD, SPACE) |------------------+
 +--------------------------+
```

Nav2 also gets 3D points of obstacles, calculated from the two cameras.

**One moment in the life of the rover:**

1. Two cameras take a picture at the same time.
2. YOLO draws a box around each person.
3. OpenCV compares both pictures and calculates how far away each person is.
4. The follower decides who the operator is and adds their position to the walked path.
5. The follower cuts the path 5 m before the operator and gives it to Nav2.
6. Nav2 calculates a speed and a turn, without hitting anything.
7. The safety node passes the command on, or sends "stop".
8. The wheels turn, the view changes, and the loop starts again.

## 4. Checked facts

Checked on 29 and 30 December 2026. None of this has been run on your laptop yet.

- Ubuntu 26.04 packages of ROS 2 Lyrical include Nav2 1.5.4, robot_localization 3.11.0 and Gazebo Jetty.
- The Docker image `osrf/ros:lyrical-desktop` exists.
- `yolo26n.pt` can be downloaded (about 5.5 MB). The Ultralytics package uses the AGPL-3.0 license, which the README will mention.

## 5. The hard parts

**A. The laptop is slow.** We measure on day 1. At half of real speed or better, we stay. Between a fifth and a half, we simplify. Below a fifth after simplifying, we move to your PC.

**B. The operator leaves the picture in turns.** At a 90° turn, the rover still looks straight ahead while the operator walks sideways. With a 110° wide camera they are out of the picture for about 1.7 s, plus the time to turn. The limit is 3 s. We use a wide camera, turn early and predict.

**C. Distance gets less exact when far away.** Twice as far means about four times the error. We measure it on day 2.

**D. The second person.** YOLO only says "person". We combine two clues: where the operator should be, and the colours of their clothes. When unsure, the rover waits.

**E. Nav2 can reverse by default.** We set the lowest speed to 0 while following.

**F. Little room in the test.** Walking 80 m takes about 67 s, so the rover may be outside 3 to 7 m for only about 6.7 s.

## 6. The plan, day by day

### Day 1: container, world, speed

**You learn:** containers with a screen, nodes, topics, Gazebo.

| Step | Who | Done when |
| --- | --- | --- |
| 1.1 Create the Git repository | You | First commit exists |
| 1.2 Dockerfile and start script | Claude | A Gazebo window opens from the container |
| 1.3 Refresh Python: a tiny publisher and subscriber | You | One node prints what the other sends |
| 1.4 Flat world with a four-wheel rover | Claude | The rover stands in the world |
| 1.5 Connect Gazebo to ROS 2 | Claude | You drive the rover from the terminal |
| 1.6 Add two cameras, a walking person and YOLO | Claude | YOLO finds the person |
| 1.7 Measure the speed | You | Laptop or PC is decided |

**Explain back:** what travels between Gazebo and the wheels?

### Day 2: safety node, console, finding people

**You learn:** state machines, safe defaults, distance from two pictures.

| Step | Who | Done when |
| --- | --- | --- |
| 2.1 Draw the states: STOPPED, MANUAL, FOLLOWING, LOST | You | We agree on every arrow |
| 2.2 Safety node, with timeout | **You**, with hints | Only it sends `/cmd_vel`, and silence means stop |
| 2.3 Tests for the safety node | **You**, with hints | They pass without Gazebo |
| 2.4 Console | Claude | WASD, SPACE and F work |
| 2.5 Distance from two pictures, on paper | You | You can explain `distance = focal length × baseline / disparity` |
| 2.6 Detector node | Claude | Error is measured at 3, 5 and 8 m |

**Explain back:** why may only one node drive the wheels?

### Day 3: position and Nav2

**You learn:** coordinate frames, combining sensors, costmaps (grids that mark where driving is dangerous).

| Step | Who | Done when |
| --- | --- | --- |
| 3.1 Frames on paper, then in RViz (a viewer for robot data) | You | You can convert one point by hand |
| 3.2 robot_localization | Claude, you test | Driven squares end near the start |
| 3.3 Obstacle points from the stereo camera | Claude | Obstacles appear in RViz |
| 3.4 Nav2, without reversing | Claude | The rover drives a fixed path |
| 3.5 Obstacle on the path, then a blocked way | You test | It goes round, or stops |

**Explain back:** what are wheel encoders and the IMU each good and bad at?

### Day 4: the follower

**You learn:** Kalman filter, matching people, keeping a distance.

| Step | Who | Done when |
| --- | --- | --- |
| 4.1 Kalman filter with numbers on paper | You | You can explain "predict, then correct" |
| 4.2 Kalman filter with NumPy | **You**, with hints | Tests pass with noisy data |
| 4.3 Pick the operator with F, and recognise them again | Claude | A second person does not confuse it |
| 4.4 Record the path, cut it 5 m before the operator | **You**, with hints | The path is visible in RViz |
| 4.5 Keep the distance and send the path to Nav2 | Claude | The rover follows a full walk |
| 4.6 Stop after 3 s without the operator | Claude | The message appears |

**Explain back:** what does the filter do during the 2 s behind the tree?

### Day 5: automatic test

| Step | Who | Done when |
| --- | --- | --- |
| 5.1 Route: 80 m, three turns, one stop, obstacle, tree, second person | Claude | The operator walks it correctly |
| 5.2 Checks with true positions | Claude, you review | The test can fail as well as pass |
| 5.3 Prove the rover does not use true positions | Claude, you check | They never reach the rover's nodes |
| 5.4 Run, measure, change one thing, repeat | Both | First pass |

### Day 6: make it reliable and hand in

| Step | Who | Done when |
| --- | --- | --- |
| 6.1 Continue tuning | Both | The test passes 5 times in a row |
| 6.2 README, including how AI was used | You, Claude reviews | A new person can start it |
| 6.3 Record the 2-minute video | You | It shows every requirement |

### Day 7: reserve

For delays and a practice interview.

## 7. How the test checks each requirement

| Requirement | Check |
| --- | --- |
| Touches nothing | Contact sensor on the rover. Simulated people may have no solid body, so we also check the distance |
| 3 to 7 m for 90% of walking time | Distance is measured many times per second |
| Never follows the second person | The chosen target is compared with both people's true positions |
| Stands still | True rover speed is close to zero during the 10 s stop |
| Stops when it loses the operator | A separate run hides the operator for longer than 3 s |
| Stops on SPACE | A separate run sends SPACE while driving |

## 8. Extras, only after the test passes

**ArduPilot and QGroundControl (about 2 days).** ArduPilot is ready-made firmware for vehicles. QGroundControl is its status screen. The safety node sends one simple command, `/cmd_vel`. Later, a small bridge can pass it to ArduPilot instead of Gazebo, and the rest of our code stays almost the same.

Known risks:

- The ArduPilot plugin supports Jetty, but its automatic builds use Ubuntu 24.04. We found no support for 26.04 in the install script of Rover 4.7.3.
- Its Guided mode needs a position estimate, usually from GPS.
- QGroundControl needs Ubuntu 24.04 or 26.04, so it must run in a container.

**Other ideas from the call:** a depth camera, a compass, position from camera and IMU together (VIO), and DINOv2 for finding obstacles.

## 9. Repository

```text
rover/
├── README.md
├── PLAN.md
├── run.sh                 ./run.sh sim   or   ./run.sh test
├── docker/
├── docs/notes.md          what you learned, in your own words
├── simulator/             the pretend world
│   ├── rover_sim/         world, rover model, people
│   └── rover_test/        automatic test, may use true positions
└── companion/             the rover's brain
    ├── rover_bringup/     launch files and settings
    └── rover_nodes/       detector, follower, safety, console
```

## 10. New words

| Word | Closest thing you know | Meaning here |
| --- | --- | --- |
| Node | Microservice | One small program |
| Topic | Pub/sub channel | Fast data, where old data is worthless |
| Message type | API schema | Shape of the data in a topic |
| Service | HTTP request | A short question and answer |
| Action | Background job with progress | "Drive this path" |
| Launch file | `docker-compose.yml` | Starts many nodes with settings |
| Package | npm package | Built with a tool called `colcon` |
| QoS | Delivery guarantees | If two sides do not match, data silently does not arrive |
| Bag | Recorded traffic you can replay | Test without the simulator |
| TF / frame | No good match | Converts "2 m ahead of the camera" to "here in the world" |
| Simulation time | Fake clock in tests | Runs slower when the laptop is busy |
| IMU | Motion sensor in a phone | Measures turning and acceleration |
| Odometry | No good match | Position calculated from movement |
| Kalman filter | No good match | Predicts, then corrects with a measurement |
