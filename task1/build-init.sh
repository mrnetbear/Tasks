sudo cp /boot/vmlinuz-7.0.0-43-generic ./vmlinuz #copy kernel to task directory as vmlinuz
sudo chown "$(id -u):$(id -g)" ./vmlinuz #changing owner to user
chmod +r ./vmlinuz #changing access rules 

mkdir -p initramfs/{bin,proc,sys,dev} #creating initramfs tree

cp /bin/busybox initramfs/bin/busybox #copying and allow busybox
chmod +x ./initramfs/bin/busybox
for a in sh mount cat echo switch_root; do #adding simple commands 
ln -sf busybox initramfs/bin/$a;
done

cat > initramfs/init <<'EOF' #generating init file
#!/bin/sh

mount -t proc proc /proc
mount -t sysfs sysfs /sys
mount -t devtmpfs devtmpfs /dev

echo
echo "Minimal initramfs is ready."
echo "Kernel command line:"
cat /proc/cmdline
echo
echo "Starting shell..."

#exec sh

exec setsid cttyhack sh

EOF

chmod +x initramfs/init

cd initramfs
pwd #intermediate check

find . -print0 | cpio --null -o -H newc | gzip -9 > ../initramfs.cpio.gz #creating archieve

cd ..

#launching qemu
qemu-system-x86_64 -kernel vmlinuz \
 -initrd initramfs.cpio.gz \
-append "console=ttyS0" \
-nographic \
-enable-kvm
