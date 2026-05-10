# lame_simulation

## Overview

This project builds a PX4 simulation Docker image and allows you to persist
the `build`, `install`, and `log` folders on your host machine.

Because Docker bind mounts override image contents, you must first extract
these folders from the container before enabling the mounts.

Follow the steps below exactly.

---

## Step 1 — Build the Docker image

From the project root:

```bash
docker compose build
```
---

## Step 2 — Temporarily disable bind mounts

In docker-compose.yml, comment out or remove the following mounts:

- ./build:/root/ws/build
- ./install:/root/ws/install
- ./log:/root/ws/log

This is required so the container can generate these folders internally.

---

## Step 3 — Start the container

```bash
docker compose up
```

Allow the workspace to build completely.

Once the build finishes successfully, stop the container:

Ctrl + C

---

## Step 4 — Start container in detached mode

```bash
docker compose up -d
```
---

## Step 5 — Copy build artifacts to host

```bash
docker cp px4_simulation:/root/ws/build ./build
docker cp px4_simulation:/root/ws/install ./install
docker cp px4_simulation:/root/ws/log ./log
```

Verify that the folders now exist on your host:

ls -la build install log

---

## Step 6 — Stop the container

docker compose down

---

## Step 7 — Re-enable bind mounts

Restore the following mounts in docker-compose.yml:

- ./build:/root/ws/build
- ./install:/root/ws/install
- ./log:/root/ws/log

---

## Step 8 — Start the simulation normally

```bash
docker compose up
```

From now on:
- build artifacts persist on your host
- no need to repeat the copy procedure
- rebuilds will reuse the mounted folders

---

## Notes

- This process is required because bind mounts do not copy data from the image.
- If you delete the build/install/log folders on the host, you must repeat this procedure.
- Alternatively, consider using named Docker volumes instead of bind mounts for cleaner persistence.
