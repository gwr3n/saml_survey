# Reproduce the LINDO result

Docker and the local `LAPI-LINUX-64x86-16.0.tar.gz` archive are required. The
image targets Linux AMD64 and reads the SMPS instance from
`python/smps/examples/stochastic_lot_sizing`.

## Getting the LINDO API archive

Request or download LINDO API from the [official LINDO Systems download
page](https://www.lindo.com/index.php/products/lingo-and-optimization-modeling/download-our-software).
Obtain the **Linux x86_64 version 16.0** archive named
`LAPI-LINUX-64x86-16.0.tar.gz`. Sign in or request access if prompted. If
version 16.0 is no longer listed, contact LINDO Systems for that release
rather than substituting another version.

Place the archive in this directory, alongside the `Dockerfile`, and keep the
exact filename. It contains the license file used by the run below; obtain and
use the archive through an authorized LINDO Systems channel.

From this directory, build the image:

```sh
docker build --platform linux/amd64 --build-context smps=../../../python/smps/examples/stochastic_lot_sizing -t lindo16-lot-sizing .
```

The container runs a Linux/AMD64 image; Docker must support that platform on
your host. You do not need to obtain or enter a separate license. The SDK
archive includes the license file used by this run. The following run command
uses POSIX shell syntax to extract it to a temporary file, mount it read-only,
and remove it when the container exits. On Windows, run it from WSL or use
equivalent PowerShell commands for the temporary-file handling and bind mount.

```sh
(
  set -eu
  license=$(mktemp "$HOME/.lndapi.XXXXXXXX")
  trap 'rm -f -- "$license"' EXIT
  tar -xOzf LAPI-LINUX-64x86-16.0.tar.gz lindoapi/license/lndapi160.lic > "$license"
  docker run --rm --platform linux/amd64 --network none \
    --mount "type=bind,source=$license,target=/run/secrets/lndapi160.lic,readonly" \
    lindo16-lot-sizing
)
```

The run should report an optimal expected cost and lower bound of **556.625**.