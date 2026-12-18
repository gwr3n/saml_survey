# syntax=docker/dockerfile:1
FROM ubuntu:24.04

ENV LINGO_22_HOME=/opt/LINGO64_22
ENV PATH="${LINGO_22_HOME}/bin/linux64:${PATH}"

RUN --mount=type=bind,source=LINGO-LINUX-64x86-22.0.tar.gz,target=/tmp/lingo.tar.gz \
    tar -xzf /tmp/lingo.tar.gz -C /opt && runlingo --version

WORKDIR /work
COPY stochastic_lot_sizing.lng .

CMD ["sh", "-ec", "license=$LINGO_22_HOME/license/linux64/lndlng22.lic; if [ ! -s \"$license\" ]; then runlingo --demo; fi; test -s \"$license\"; exec runlingo stochastic_lot_sizing.lng"]
