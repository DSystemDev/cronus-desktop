echo "----------------------"
echo "|   Cronus Updater   |"
echo "----------------------"
echo "This script will update the system."
confirm -d n "Continue?"
echo "----------------------"

echo "Available SATA disks:"
disk sata
echo "----------------------"
read -d "${1:-sata0p1}" PART "Which partition do you want to update?"
if "${PART}" !startswith "sata"
    echo "Only SATA disks can be used for Cronus."
    exit
fi
echo "This will rewrite partition ${PART}."
confirm -d n "Continue?"
echo "----------------------"

echo "Remounting the primary partition ${PART}..."
remount ${PART} rw

echo "Updating the system..."
copytree / /mnt/${PART}
rm /mnt/${PART}/install.ss
rm /mnt/${PART}/update.ss
echo "----------------------"

echo "Update complete! You can reboot now."
