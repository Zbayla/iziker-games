#!/usr/bin/env python3
"""Say whether an iPhone is ready over USB: prints ready, blocked or missing."""
import plistlib, socket, struct, subprocess

def listed():
    s = socket.socket(socket.AF_UNIX)
    s.settimeout(5)
    s.connect("/var/run/usbmuxd")
    body = plistlib.dumps({"MessageType": "ListDevices", "ClientVersionString": "play", "ProgName": "play"})
    s.sendall(struct.pack("<IIII", 16 + len(body), 1, 8, 1) + body)
    f = s.makefile("rb")
    size = struct.unpack("<IIII", f.read(16))[0]
    devices = plistlib.loads(f.read(size - 16)).get("DeviceList", [])
    return any(d["Properties"].get("ConnectionType") == "USB" for d in devices)

if listed():
    print("ready")
else:
    usb = subprocess.run(["ioreg", "-p", "IOUSB", "-w0"], capture_output=True, text=True).stdout
    print("blocked" if "iPhone" in usb or "iPad" in usb else "missing")
