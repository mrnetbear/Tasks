#!/bin/sh
rm -fr initramfs* #deleting generated init files

if [ -z $(find init* 2>/dev/null) ] #reviewing
then
echo "initramfs successfully cleaned!"
else
echo "Warning! initramfs weren't cleaned!"
fi

rm -fr vmlin* #removing kernel copy


if [ -z $(find v* 2>/dev/null) ] #reviewing
then
echo "vmlinuz successfully cleaned!"
else
echo "Warning! vmlinuz weren't cleaned!"
fi
