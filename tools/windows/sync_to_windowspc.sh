#!/bin/bash
# Copies the repo (with extgen's generated CMake files, without build outputs) from this laptop to the Windows PC
# (the folder PC_FOLDER, for example PC_FOLDER='C:\build'). Run tools/mac/pull_generated.sh first after an extgen run.
set -e
cd "$(dirname "$0")/../../.."
tar cf - --exclude=out --exclude='_work*' --exclude='*.dll' --exclude='*.dylib' --exclude='*.so' --exclude='*.zip' \
  --exclude='*.xcframework' --exclude=.git GMVoiceFX \
  | ssh windowspc "cd /d ${PC_FOLDER:?a folder on that machine} && tar xf -"
