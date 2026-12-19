#!/bin/bash
# Copies this repository to a Windows test PC: push.sh <ssh name> (its folder there: C:\gmx\gmrender3d\ext)
cd "$(dirname "$0")/../.."
tar cf - --exclude=.git --exclude=out --exclude='*.dll' --exclude='*.so' --exclude='*.dylib' --exclude='*.zip' --exclude='*.xcframework' --exclude=./trial --exclude=docs . |
  ssh -o BatchMode=yes "${1:?ssh name of the Windows PC}" 'powershell -NoProfile -Command "New-Item -ItemType Directory -Force C:\gmx\gmrender3d\ext | Out-Null; Set-Location C:\gmx\gmrender3d\ext; tar xf -"' 2>&1 | grep -v "^\*\*\|future"
