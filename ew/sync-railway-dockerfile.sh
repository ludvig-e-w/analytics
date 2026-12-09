#!/bin/sh
# Rebuild ew/railway.Dockerfile from the upstream Dockerfile (run after merging upstream).
cd "$(dirname "$0")/.." || exit 1
{
  echo "# Generated from ../Dockerfile by ew/sync-railway-dockerfile.sh. Do not edit by hand."
  echo "# Railway rejects Docker VOLUME lines; it mounts a Railway volume at /var/lib/plausible."
  sed '/^VOLUME /d' Dockerfile
} > ew/railway.Dockerfile
