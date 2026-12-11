#!/bin/sh
# Minimal boot steps: pseudo file systems, hostname, loopback.
mount -t proc proc /proc
mount -t sysfs sysfs /sys
mount -t devtmpfs devtmpfs /dev
mkdir -p /dev/pts /dev/shm
mount -t devpts devpts /dev/pts
mount -t tmpfs tmpfs /tmp
mount -t tmpfs tmpfs /run
chmod 1777 /tmp
hostname "$(cat /etc/hostname)"
ip link set lo up 2>/dev/null
# allow ping without root or file capabilities
echo "0 2147483647" > /proc/sys/net/ipv4/ping_group_range 2>/dev/null
