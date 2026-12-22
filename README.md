# Cronus Desktop

Cronus Desktop is a graphical operating system for x86_64 fully written in [D language](https://dlang.org).

This project was born as a revamped and reorganized version of [DIOS](https://github.com/gecko0307/dios). Cronus has a relatively stable system core and is currently in a process of migration to the DSystemDev organization established to host all of its components, including [the kernel](https://github.com/DSystemDev/kernel), [ulib runtime library](https://github.com/DSystemDev/ulib), userland software, scripts, and the integrated build system. This repository provides a workflow for building the desktop distribution of Cronus ready to copy on a boot medium such as a USB drive.

**Important note**: Cronus is experimental software currently in an alpha stage. At this time, the system is not sufficiently user-friendly for an average user to install it on their computer as a replacement for Windows. Use with caution.

[![Screenshot1](media/screenshot1.jpg?raw=true)](media/screenshot1.jpg?raw=true)

## Notes

- Cronus doesn't aim to replicate either Unix or Windows. While some parts of the system are modeled after Unix and others are inspired by Windows, these design choices are primarily intended to maintain familiarity with existing systems and provide a better user experience.
- Cronus uses a monolithic kernel with all device drivers built in. It is primarily designed for modern computers and does not support legacy hardware.
- Cronus is an ELF kernel that requires a bootloader. Currently, only the [Limine](https://github.com/limine-bootloader/limine) bootloader is supported.
- The whole system can live on ESP. Default workflow in this repository assumes booting from a GPT-partitioned USB mass storage device on UEFI systems. CD images are no longer generated. Simply build the kernel and the userland, and copy the contents of the `bootdisk` folder to a FAT32-formatted USB drive. Select it as the first boot device in UEFI settings. It is possible to install Cronus on a SATA disk, but the process is not yet streamlined, and Cronus does not have a user-friendly graphical installer. In practice, there is currently no reason to install the system permanently due to a very limited software base, but if you still want to try, see [installation.md](doc/installation.md) for details.
- Cronus treats the CMOS time as local wall-clock time, like Windows. The kernel internally stores UTC time and a signed timezone offset from UTC in minutes defined in `/kernel/timezone.txt` file. For example, for UTC+3 this file should say `180`. A missing or invalid file defaults to `0`, meaning that the reported wall-clock time will be in UTC.
- Most userland programs are minimal reference implementations and may not meet everyone's needs. Any program can be replaced with an alternative implementation, including the graphics server.

## Features

Kernel:

- Cronus is compatible with both UEFI and BIOS, but the current distribution forkflow supports only UEFI
- UEFI GOP (or VESA) framebuffer
- SSE2, AVX
- IDT, GDT
- Bitmap page-frame allocator
- Low-latency HPET-based timer with legacy PIT fallback. Configurable system tick frequency (250 Hz by default)
- Minimal ACPI table reader
- I/O APIC, Local APIC
- CMOS date-time
- PCI enumeration
- Block device interface
- FAT32 (read-write) and exFAT (read-only)
- AHCI driver
- xHCI driver. USB keyboard and mouse; mass storage devices; USB hot-plug support; USB hubs support
- PS/2 keyboard and mouse
- A shell with built-in kernel commands; shell scripts
- Multi-tasking userspace; multithreading; system calls; process privilege management
- I/O channels
- Inter-process communication based on message passing
- Virtual filesystem; multiple mount points; any detected volume can be mounted as the filesystem root
- RAM filesystem image loaded from a TAR archive (`rootfs.tar`) provided by the bootloader
- SATA disk partitioning and FAT32 formatting
- Built-in VBoxVGA driver with dynamic screen resizing - no need to install VirtualBox Guest Additions
- Ethernet interface; Realtek RTL8168 and Intel e1000 drivers
- IPv4, DHCP, ICMP, UDP, TCP, DNS
- Client-server audio stack; Intel High Definition Audio and AC'97 drivers.

Userland:

- Application runtime library (ulib), work-in-progress libc
- System Broker, a service for managing centralized public information in the system and connecting applications with each other
- Graphics server (GFXD), windowed applications, transparent windows
- Work-in-progress desktop manager with a taskbar and shortcuts
- Desktop toast notifications
- TTF font rasterization (with subpixel rendering) based on D port of [stb_truetype](https://github.com/nothings/stb/blob/master/stb_truetype.h). UTF-8 support
- Basic UI toolkit for windowed apps: button, checkbox, list view, text field
- Software 3D rendering API - port of [MiniGL](https://github.com/gecko0307/minigl)
- Experimental [GScript 3](https://github.com/gecko0307/gscript3) scripting language port
- A number of basic built-in desktop apps, including a 3D game demo
- System Audio, a sound server/mixer
- Command-line WAV/MP3/MOD player (`aplay`).

## Major Architectural Quirks

- Cronus does not support dynamic linking and probably [never will](https://harmful.cat-v.org/software/dynamic-linking/).
- Cronus is designed as a purely single-user system, so there is no distinction between a normal user and a superuser, like in Unix. Rights are granted manually, per-process, using administrator password prompt.
- There are no device files like in Unix. Block devices and partitions are managed separately from the virtual filesystem and available under symbolic names such as `sata0p2` or `usb0p1`. However, they should be mounted to the filesystem for access from applications, and the mounting process is analogous to Unix.
- `args[0]` of the process entry point is **not** the executable name! `args` contain only command line arguments. To get the process name, use `uprocName`. To get the full executable path of the process, use `uprocPath`.

## User Interface

Cronus can be used in two modes: the kernel shell mode and the graphics mode. After successful initialization, given the `gfx` agrument, the kernel immediately starts the graphics server and the desktop manager and runs the shell at the background. You can always switch to the shell with `Ctrl+F1` and back to graphics with `Ctrl+F2`. Available shell commands are listed [here](doc/commands.md).

In the graphics mode, you can open a terminal window by pressing a launcher button. Terminal's possibilities are quite limited at the moment, but you already can run built-in programs. For example:

- `about` - prints the information about the system
- `time` - prints current date and time
- `file /home/hello.txt` - prints a text file
- `image /home/lake.tga &` - displays a TGA image
- `blackboard &` - a simple sketching app
- `clock` - a digital clock
- `truetype /etc/fonts/LiberationSans-Regular.ttf &` - TTF font rasterization demo
- `aplay music.mp3` - play an MP3 file.

Full list of built-in programs is [here](doc/programs.md).

## Building

Cronus Desktop uses a specialized build system written in Python that compiles the entire OS. It does the following:

- Compiles the kernel (`bootdisk/kernel64.bin`)
- Compiles ulib (`bootdisk/lib/libulib.a`)
- Compiles userland programs (`bootdisk/bin/*.elf`)
- Builds the root filesystem image (`bootdisk/boot/rootfs.tar`).

Prerequisites:

- Recent [LDC](https://github.com/ldc-developers/ldc)
- [NASM](http://www.nasm.us)
- Python (for running the build script).

Run `python build.py` to build everything.

Run `python build.py kernel` to build only the kernel.

Run `python build.py ulib` to build only ulib.

Run `python build.py user` to build only the userland.

## Running in QEMU

Prerequisites:

- Tianocore's [Open Virtual Machine Firmware](https://wiki.osdev.org/OVMF) (`OVMF.fd`)
- [fstool](https://github.com/KarpelesLab/fstool)

Create a USB stick image from the contents of `bootdisk`:

```
python build.py usb
```

Then run

```
qemu-system-x86_64 -cpu max,+rdrand -m 512M -bios OVMF.fd -vga std ^
-device qemu-xhci,id=xhci ^
-device usb-mouse,bus=xhci.0,port=1 ^
-drive if=none,id=usbstick,file=usbstick.img,format=raw ^
-device usb-storage,bus=xhci.0,port=2,drive=usbstick,bootindex=1 ^
-drive if=none,id=hd0,file=disk.img,format=raw ^
-device ich9-ahci,id=ahci ^
-device ide-hd,drive=hd0,bus=ahci.0,bootindex=2 ^
-netdev user,id=net0 ^
-device e1000,netdev=net0 ^
-object filter-dump,id=dump0,netdev=net0,file=cronus-net.pcap ^
-audiodev sdl,id=snd0,in.voices=0 ^
-device AC97,audiodev=snd0 ^
-display sdl,gl=on -rtc base=localtime -d guest_errors
```

## Running in VirtualBox

You still need fstool to make the image and QEMU to convert it to *.vdi format:

```
qemu-img convert -f raw -O vdi usbstick.img usbstick.vdi
```

Create a new virtual machine named "Cronus". Choose type "Other", version "Other/Unknown (64-bit)". It is recommended to set at least 512M of RAM.

In system settings, enable EFI. Add a USB controller and add a storage device to it. Use `usbstick.vdi` image.
