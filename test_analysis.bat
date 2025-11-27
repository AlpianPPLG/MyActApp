#!/bin/bash
# Test script to check for syntax errors
cd /d "D:\Development\MyActApp"
flutter analyze --no-fatal-infos
echo "Analysis complete"