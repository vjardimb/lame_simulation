# lame_simulation


docker compose build

disable build, install and log mounts

docker compose up

docker compose up -d   # with the mounts REMOVED temporarily
docker cp px4_simulation:/root/ws/build ./build
docker cp px4_simulation:/root/ws/install ./install
docker cp px4_simulation:/root/ws/log ./log

stop the container

re-enable the build, install and log mounts

docker compose up
