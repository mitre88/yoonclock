#!/bin/bash
# Symlinks the shared, cross-platform face code into the AssetGen target so the
# renderer and the iOS app compile the exact same source (single source of truth).
set -euo pipefail
cd "$(dirname "$0")/Sources/AssetGen"

SHARED=(
  "Design/Palette.swift"
  "Model/ClockTime.swift"
  "Model/ClockFace.swift"
  "Model/GlyphSequence.swift"
  "Rendering/PixelFont.swift"
  "Rendering/SevenSegment.swift"
  "Rendering/VectorNumerals.swift"
  "Faces/ClockFaceView.swift"
)

for f in "${SHARED[@]}"; do
  base="$(basename "$f")"
  rm -f "$base"
  ln -s "../../../../Yoonclock/Shared/$f" "$base"
  echo "linked $base"
done
