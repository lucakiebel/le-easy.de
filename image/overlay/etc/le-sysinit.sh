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
# network card (NE2000 emulated by v86), address and DNS via DHCP from the virtual router
depmod 2>/dev/null
modprobe af_packet 2>/dev/null
if modprobe ne2k-pci 2>/dev/null; then
  ip link set eth0 up 2>/dev/null
  udhcpc -i eth0 -b -q -t 10 >/dev/null 2>&1 &
fi
