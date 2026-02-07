up:
    docker compose up -d

stop:
    docker compose stop

down:
    docker compose down

logs:
    docker compose logs -f

enter_ros_1:
    docker exec -it ros_1 bash

enter_ros_2:
    docker exec -it ros_2 bash

enter_ros_3:
    docker exec -it ros_3 bash

build:
    docker build --network=host -t ros2_docker .

run:
    docker run -it --rm --name ros_production ros2_docker bash
