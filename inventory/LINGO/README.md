# Reproduce the LINGO result

Docker and the local `LINGO-LINUX-64x86-22.0.tar.gz` archive are required. The
image targets Linux AMD64. If it finds no license, it creates a demo license
inside the container.

## Getting the LINGO archive

Download LINGO from the [official LINDO Systems download page](https://www.lindo.com/index.php/products/lingo-and-optimization-modeling/download-our-software).
Obtain the **Linux x86_64 version 22.0** distribution named
`LINGO-LINUX-64x86-22.0.tar.gz`. The vendor may require you to request access or
sign in; if version 22.0 is no longer listed, contact LINDO Systems for that
release rather than substituting a different version.

Put the downloaded archive in this directory, alongside the `Dockerfile`, and
keep the exact filename above. The Docker build reads it from this location.

From this directory, build and run the image:

```sh
docker build --platform linux/amd64 -t lingo22-lot-sizing .
docker run --rm --platform linux/amd64 --network none lingo22-lot-sizing
```

The solver should report an optimal expected cost and objective bound of
**556.625**.