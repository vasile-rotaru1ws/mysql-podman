# MySQL 5.7 in a Container.

It is easy to use MySQL in a container if you only need the DB.
Just use the provided `docker-compose.yml` with the familiar commands.
Of course, you also need docker. Or podman which I use.

```Console
$ podman-compose up -d
$ podman-compose down
```

The problem is when you also need to use `mysql`/`mysqldump` as well.
The problem is that the MySql 5.7 is quite old. And while many Linux
distribution include a `mysql-client` package it can be not compatible with MySql 5.7.
Which happens to be the case on Debian 13. And copying them from container to
the host may not work, because those executables use shared libraries which
are no longer provided.

So there are also two shell scripts which may need some tailoring for your
environment.

To use them, copy/symlink them as `mysql`/`mysqldump` somewhere in the path.
`$HOME/.local/bin` is popular choice as of late.

What the scripts do on top of running the client in the container:

* `localhost` as host (e.g. `--host=localhost`, which StdPOS passes) is rewritten to `127.0.0.1`:
  inside the container `localhost` means a Unix socket, where no server runs. With no host at all,
  `-h 127.0.0.1` is added.
* `/var/opt/extenda` is mounted too, because the StdPOS server writes its DB dumps (`backupPath`)
  to `/var/opt/extenda/pos/db`.
* `MYSQL_CLIENT_IMAGE` picks the client image (default `docker.io/library/mysql:5.7`). The 5.7
  client also works against a MySQL 8.4 server (with `mysql_native_password` users); an 8.x
  `mysqldump` against a 5.7 server needs `--column-statistics=0`, so keep 5.7 as the default.
