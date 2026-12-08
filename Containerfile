# syntax=docker/dockerfile:1
FROM docker.io/library/archlinux:latest

ARG FLAVOR=base
ENV FLAVOR=${FLAVOR}

COPY build_files /build
COPY pkgs /pkgs
COPY system_files /system_files

RUN /build/00-bootstrap.sh \
 && /build/01-rootfs.sh \
 && /build/02-packages.sh \
 && /build/03-local-packages.sh \
 && cp -a /system_files/. / \
 && /build/04-finalize.sh \
 && rm -rf /build /pkgs /system_files \
 && bootc container lint --no-truncate

LABEL containers.bootc=1
