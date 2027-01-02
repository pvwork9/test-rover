#!/usr/bin/env bash
# Usage: ./run.sh sim     build the image if needed, then open Gazebo
#        ./run.sh shell   open a terminal in the container
set -euo pipefail
cd "$(dirname "$0")"

IMAGE=person-rover:dev
NAME=person-rover

start() {
    : "${DISPLAY:?No screen found. Run this from a desktop terminal.}"
    if [[ $(id -u) != 1000 ]]; then
        echo "Warning: your user ID is $(id -u), not 1000. Windows or shared files may not work." >&2
    fi

    # Graphics: pass in the device and the numbers of the groups that own it.
    local gpu=() node
    if [[ -e /dev/dri ]]; then
        gpu+=(--device /dev/dri)
        for node in /dev/dri/card* /dev/dri/renderD*; do
            [[ -e $node ]] && gpu+=(--group-add "$(stat -c %g "$node")")
        done
    else
        echo "Warning: no /dev/dri. Gazebo will use slow software rendering." >&2
    fi

    docker build -t "$IMAGE" docker
    docker run --rm -it --init --name "$NAME" \
        --env DISPLAY --env QT_X11_NO_MITSHM=1 \
        --env GZ_SIM_RESOURCE_PATH=/workspace/simulator/rover_sim/models \
        --volume /tmp/.X11-unix:/tmp/.X11-unix:ro \
        --volume "$PWD:/workspace" \
        --shm-size 512m \
        "${gpu[@]}" \
        "$IMAGE" "$@"
}

case "${1:-}" in
    sim)
        start ros2 launch simulator/rover_sim/launch/sim.launch.py
        ;;
    shell)
        if [[ -n $(docker ps -q --filter "name=^${NAME}$") ]]; then
            docker exec -it "$NAME" bash
        else
            start bash
        fi
        ;;
    *)
        sed -n '2,3s/^# //p' "$0"
        exit 1
        ;;
esac
