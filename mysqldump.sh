#!/bin/bash
# Script to run the mysqldump client inside a Podman container

# Execute the mysql client inside the container, passing all arguments ($@)
podman run --rm -i \
    --network=host \
    -v "$HOME/Extenda:$HOME/Extenda" \
    -v "$(pwd):$(pwd)" \
    mysql:5.7 \
    mysqldump "$@"
