#!/bin/bash

exit 0

sudo -E apt update
sudo -E apt install dnsmasq wget
sudo -E apt install tftp-hpa

sudo mkdir -p /srv/tftp
pushd /srv/tftp
sudo -E wget https://boot.netboot.xyz/ipxe/netboot.xyz.efi
sudo -E wget https://boot.netboot.xyz/ipxe/netboot.xyz.kpxe
sudo -E wget http://boot.netboot.xyz/menu.ipxe
#wget -r -np -nH --cut-dirs=1 http://boot.netboot.xyz/
ls -l
popd
#sudo chmod 666 /srv/tftp/*
tftp localhost


#cat > /tmp/netboot.conf <<EOF
#port=0
#
#log-dhcp
#
#enable-tftp
#tftp-root=/srv/tftp
#
#dhcp-range=10.1.215.0,proxy
#
#pxe-service=X86-64_EFI,"Netboot.xyz UEFI",netboot.xyz.efi
#EOF

# Change eno1
cat > /tmp/netboot.conf <<EOF
port=0

interface=eno1
bind-interfaces

dhcp-range=10.1.215.220,10.1.215.230,255.255.255.0,12h

dhcp-option=3,10.1.215.215
dhcp-option=6,10.1.215.215

enable-tftp
tftp-root=/srv/tftp

dhcp-match=set:efi-x86_64,option:client-arch,7
dhcp-boot=tag:efi-x86_64,netboot.xyz.efi
EOF

sudo cp /tmp/netboot.conf /etc/dnsmasq.d/netboot.conf

sudo systemctl restart dnsmasq
sudo systemctl status dnsmasq

sudo ufw allow 69/udp
sudo ufw allow 4011/udp

sudo mkdir -p /srv/http/ubuntu24
sudo mv ~/Downloads/ubuntu-24.04.4-desktop-amd64.iso /srv/http/ubuntu24

sudo mkdir -p /mnt/ubuntu-iso
sudo mount -o loop /srv/http/ubuntu24/ubuntu-24.04.4-desktop-amd64.iso /mnt/ubuntu-iso
sudo cp /mnt/ubuntu-iso/casper/vmlinuz /srv/http/ubuntu24/
sudo cp /mnt/ubuntu-iso/casper/initrd /srv/http/ubuntu24/
sudo umount /mnt/ubuntu-iso


sudo python3 -m http.server 80 --bind 10.1.215.215


# In browser without proxy.
#curl -I http://10.1.215.215/ubuntu24/vmlinuz
#curl -I http://10.1.215.215/ubuntu24/initrd
#curl -I http://10.1.215.215/ubuntu24/ubuntu-24.04.4-desktop-amd64.iso
wget http://10.1.215.215/ubuntu24/ubuntu-24.04.4-desktop-amd64.iso

cat > /tmp/menu.ipxe <<EOF
#!ipxe

echo Booting Ubuntu 24.04 installer...

kernel http://10.1.215.215/ubuntu24/vmlinuz \
    ip=dhcp \
    url=http://10.1.215.215/ubuntu24/ubuntu-24.04.4-desktop-amd64.iso

initrd http://10.1.215.215/ubuntu24/initrd

boot
EOF
sudo cp /tmp/menu.ipxe /srv/tftp/
