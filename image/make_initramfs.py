#!/usr/bin/env python3
"""Packs a directory into a gzip-compressed newc cpio archive (initramfs).

Why not `cpio`: the build runs without root, so every file on disk belongs to the
build user. This script writes uid/gid 0 for everything, keeps the permission bits
(including setuid for sudo) and adds the device nodes the kernel needs at boot.
"""
import gzip
import os
import stat
import sys

# (path, mode, major, minor) for nodes that must exist before devtmpfs is mounted
DEVICE_NODES = [
    ("dev/console", stat.S_IFCHR | 0o600, 5, 1),
    ("dev/null", stat.S_IFCHR | 0o666, 1, 3),
]


# Paths (relative to the image root) that belong to a normal user instead of root: (prefix, uid, gid)
OWNER_RULES = [("home/lerner", 1000, 1000)]


def owner_of(name):
    for prefix, uid, gid in OWNER_RULES:
        if name == prefix or name.startswith(prefix + "/"):
            return uid, gid
    return 0, 0


def header(ino, mode, nlink, mtime, size, rdev_major, rdev_minor, name):
    uid, gid = owner_of(name)
    fields = [
        ino, mode, uid, gid, nlink, mtime, size,
        0, 0,  # dev major/minor of the file system, unused
        rdev_major, rdev_minor,
        len(name) + 1, 0,
    ]
    return b"070701" + b"".join(b"%08X" % f for f in fields) + name.encode() + b"\0"


def pad(length):
    return b"\0" * (-length % 4)


def main(source, target):
    ino = 1
    seen_devices = {n for n, *_ in DEVICE_NODES}
    with gzip.open(target, "wb", compresslevel=9) as out:

        def write(name, mode, size=0, data=b"", nlink=1, major=0, minor=0, mtime=0):
            nonlocal ino
            head = header(ino, mode, nlink, mtime, size, major, minor, name)
            out.write(head + pad(len(head)))
            if data:
                out.write(data + pad(len(data)))
            ino += 1

        for dirpath, dirnames, filenames in os.walk(source):
            dirnames.sort()
            rel_dir = os.path.relpath(dirpath, source)
            entries = [(d, True) for d in dirnames] + [(f, False) for f in sorted(filenames)]
            if rel_dir == ".":
                rel_dir = ""
            for entry, _ in entries:
                path = os.path.join(dirpath, entry)
                name = os.path.join(rel_dir, entry)
                if name in seen_devices:
                    continue
                st = os.lstat(path)
                mode = st.st_mode
                mtime = int(st.st_mtime)
                if stat.S_ISLNK(mode):
                    target_bytes = os.readlink(path).encode()
                    write(name, mode, len(target_bytes), target_bytes, mtime=mtime)
                elif stat.S_ISDIR(mode):
                    write(name, mode, nlink=2, mtime=mtime)
                elif stat.S_ISREG(mode):
                    with open(path, "rb") as handle:
                        data = handle.read()
                    write(name, mode, len(data), data, mtime=mtime)
                # sockets, fifos and device nodes from the host are skipped on purpose
        for name, mode, major, minor in DEVICE_NODES:
            write(name, mode, major=major, minor=minor)
        write("TRAILER!!!", 0)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("usage: make_initramfs.py <source-dir> <target.cpio.gz>")
    main(sys.argv[1], sys.argv[2])
