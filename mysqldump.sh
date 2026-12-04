#!/bin/bash
# Script to run the mysqldump client inside a Podman container

# If no host (-h) argument is passed, default to 127.0.0.1 to force TCP
# Inside the container 'localhost' means a Unix socket, where no server runs:
# rewrite it to 127.0.0.1 (POS passes --host=localhost to mysqldump/mysql)
HAS_HOST=0
ARGS=()
for arg in "$@"; do
    case "$arg" in
        --host=localhost) arg="--host=127.0.0.1" ;;
        -hlocalhost) arg="-h127.0.0.1" ;;
        localhost) [ "${ARGS[-1]:-}" = "-h" ] && arg="127.0.0.1" ;;
    esac
    case "$arg" in
        -h*|--host=*) HAS_HOST=1 ;;
    esac
    ARGS+=("$arg")
done

# Build default args array
EXTRA_ARGS=""
if [ $HAS_HOST -eq 0 ]; then
    EXTRA_ARGS="-h 127.0.0.1"
fi

# Client image: MYSQL_CLIENT_IMAGE (default mysql:5.7, which also works against 8.4 servers)
# Execute the mysql client inside the container, passing all arguments ($@)
exec podman run --rm -i \
    --network=host \
    -v "$HOME/Extenda:$HOME/Extenda" \
    -v /var/opt/extenda:/var/opt/extenda \
    -v "$(pwd):$(pwd)" \
    "${MYSQL_CLIENT_IMAGE:-docker.io/library/mysql:5.7}" \
    mysqldump $EXTRA_ARGS "${ARGS[@]}"
