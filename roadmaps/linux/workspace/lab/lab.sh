#!/bin/sh
# lab.sh: tiny QEMU and cloud-init lab, no libvirt needed.
#
#   lab.sh up <name> [image.qcow2]   create (first time) and start a VM from a cloud image
#   lab.sh ssh <name> [cmd...]       ssh into it as the user from user-data.yaml
#   lab.sh down <name>               power it off
#   lab.sh rm <name>                 delete its disk and seed (the base image stays)
#   lab.sh list                      list VMs and whether they run
#
# Base images go in lab/images/ (ignored by git). Each VM gets a qcow2 overlay on the
# base image, a cloud-init seed built from user-data.yaml, and an SSH port forwarded
# to 127.0.0.1:22NN, where NN comes from the order the VMs were created in.

set -eu
SELF=$(cd "$(dirname "$0")" && pwd)/$(basename "$0")
cd "$(dirname "$SELF")"

IMAGES=images
VMS=vms
DEFAULT_IMAGE=${LAB_IMAGE:-$IMAGES/debian-12-genericcloud-amd64.qcow2}
LAB_USER=${LAB_USER:-hunter}

die() { echo "lab: $*" >&2; exit 1; }
port_of() { cat "$VMS/$1/port"; }
pid_of() { cat "$VMS/$1/pid" 2>/dev/null || true; }
running() { p=$(pid_of "$1"); [ -n "$p" ] && kill -0 "$p" 2>/dev/null; }

seed() {       # build the cloud-init NoCloud seed image for a VM
    dir="$VMS/$1"
    key=$(cat "$HOME"/.ssh/id_ed25519.pub 2>/dev/null || true)
    [ -n "$key" ] || die "no ~/.ssh/id_ed25519.pub: create a key with ssh-keygen -t ed25519"
    sed "s|@USER@|$LAB_USER|; s|@KEY@|$key|; s|@HOST@|$1|" user-data.yaml > "$dir/user-data"
    printf 'instance-id: %s\nlocal-hostname: %s\n' "$1" "$1" > "$dir/meta-data"
    if command -v cloud-localds >/dev/null; then
        cloud-localds "$dir/seed.img" "$dir/user-data" "$dir/meta-data"
    else
        xorriso -as mkisofs -quiet -output "$dir/seed.img" -volid cidata -joliet -rock \
            "$dir/user-data" "$dir/meta-data"
    fi
}

cmd=${1:-help}
[ $# -gt 0 ] && shift

case "$cmd" in
up)
    [ $# -ge 1 ] || die "usage: lab.sh up <name> [image]"
    name=$1; image=${2:-$DEFAULT_IMAGE}; dir="$VMS/$name"
    running "$name" && die "$name is already running"
    if [ ! -d "$dir" ]; then
        [ -f "$image" ] || die "base image $image not found: download a cloud image into $IMAGES/"
        mkdir -p "$dir"
        n=$(find "$VMS" -mindepth 1 -maxdepth 1 -type d | wc -l)
        echo $((2200 + n)) > "$dir/port"
        qemu-img create -q -f qcow2 -F qcow2 -b "$(realpath "$image")" "$dir/disk.qcow2" 20G
        seed "$name"
    fi
    accel=tcg; [ -w /dev/kvm ] && accel=kvm
    qemu-system-x86_64 -machine q35,accel=$accel -cpu max -smp 2 -m 2G \
        -drive file="$dir/disk.qcow2",if=virtio -drive file="$dir/seed.img",if=virtio,format=raw \
        -nic user,model=virtio-net-pci,hostfwd=tcp:127.0.0.1:"$(port_of "$name")"-:22 \
        -display none -serial file:"$dir/console.log" -daemonize -pidfile "$dir/pid"
    echo "lab: $name is booting, ssh with: lab.sh ssh $name (console log in $dir/console.log)"
    ;;
ssh)
    [ $# -ge 1 ] || die "usage: lab.sh ssh <name> [cmd...]"
    name=$1; shift
    exec ssh -p "$(port_of "$name")" -o StrictHostKeyChecking=accept-new \
        -o UserKnownHostsFile="$VMS/$name/known_hosts" "$LAB_USER@127.0.0.1" "$@"
    ;;
down)
    [ $# -eq 1 ] || die "usage: lab.sh down <name>"
    running "$1" || die "$1 is not running"
    kill "$(pid_of "$1")" && rm -f "$VMS/$1/pid"
    ;;
rm)
    [ $# -eq 1 ] || die "usage: lab.sh rm <name>"
    running "$1" && die "$1 is running, stop it first"
    rm -rf "${VMS:?}/$1"
    ;;
list)
    for d in "$VMS"/*/; do
        [ -d "$d" ] || continue
        n=$(basename "$d"); s=stopped; running "$n" && s=running
        echo "$n port $(port_of "$n") $s"
    done
    ;;
*)
    sed -n '2,12p' "$SELF" | sed 's/^# \{0,1\}//'
    ;;
esac
