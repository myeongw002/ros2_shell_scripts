#!/usr/bin/env bash
# File: ~/ros2_launch/ouster_driver.sh

set -e

# 1. ROS 2 환경 불러오기
source ~/scripts/ros2_settings.sh

# 2. Ctrl+C (SIGINT) 또는 종료 시 launch 프로세스 정리
cleanup() {
  echo "[INFO] Caught Ctrl+C. Shutting down ros2 launch..."
  kill -INT "$LAUNCH_PID" 2>/dev/null || true
  wait "$LAUNCH_PID"
  echo "[INFO] Launch terminated. Closing terminal."
  exit 0
}
trap cleanup INT

# 3. ros2 launch 백그라운드 실행
ros2 launch jpeg_compressor jpeg_compressor.launch.py &
LAUNCH_PID=$!

# 4. 종료까지 대기
wait "$LAUNCH_PID"

