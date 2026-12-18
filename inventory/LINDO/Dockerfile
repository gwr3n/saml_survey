# syntax=docker/dockerfile:1
FROM ubuntu:24.04 AS build

RUN apt-get update && apt-get install -y --no-install-recommends gcc libc6-dev \
    && rm -rf /var/lib/apt/lists/*
RUN --mount=type=bind,source=LAPI-LINUX-64x86-16.0.tar.gz,target=/tmp/lapi.tar.gz \
    tar -xzf /tmp/lapi.tar.gz -C /opt lindoapi/include lindoapi/bin/linux64

COPY stochastic_lot_sizing.c /src/
RUN gcc -std=c11 -Wall -Wextra -Werror -O2 \
    -I/opt/lindoapi/include /src/stochastic_lot_sizing.c \
    -L/opt/lindoapi/bin/linux64 -llindo64 -o /usr/local/bin/solve-lot-sizing

FROM ubuntu:24.04
ENV LINDOAPI_HOME=/opt/lindoapi
ENV LD_LIBRARY_PATH=/opt/lindoapi/bin/linux64
ENV LINDOAPI_LICENSE_FILE=/run/secrets/lndapi160.lic

COPY --from=build /opt/lindoapi/bin/linux64/*.so* /opt/lindoapi/bin/linux64/
COPY --from=build /usr/local/bin/solve-lot-sizing /usr/local/bin/
WORKDIR /work
COPY --from=smps lot_sizing.cor lot_sizing.tim lot_sizing.sto ./
# LINDO requires a bare ROOT token and new uncertainty in each recourse stage.
RUN sed -i "s/'ROOT'/ROOT  /" lot_sizing.sto \
    && sed -E -i '/[[:space:]]P[256][[:space:]]*$/d' lot_sizing.tim
# Leave only the setup variables, declared by BV bounds, as integer.
RUN sed -i '/MARKER/d' lot_sizing.cor
CMD ["solve-lot-sizing"]
