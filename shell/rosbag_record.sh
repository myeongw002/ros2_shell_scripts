#!/usr/bin/env bash
set -euo pipefail

# === ROS 환경 ===
set +u  # allow undefined variables during source
source ~/scripts/ros2_settings.sh
set -u

cd ~/ROS/rosbag/

cd "$HOME/ROS/rosbag"

# 3) ros2 bag을 새 세션에서 실행(터미널 SIGHUP과 분리)
#    - 세션 PGID를 얻어 그룹 신호 전송(INT/TERM)을 쉽게 함
setsid bash -c 'exec ros2 bag record /flir_camera/image_colored/compressed /ouster/points' &
BAG_PID=$!
PGID=$(ps -o pgid= "$BAG_PID" | tr -d ' ')

# 4) 터미널이 닫히거나(=SIGHUP) 스크립트가 끝날 때, 세션 전체에 SIGINT → 정상 종료 유도
cleanup() {
  echo "[INFO] Sending SIGINT to ros2 bag (PGID=$PGID, PID=$BAG_PID)..."
  kill -INT -"$PGID" 2>/dev/null || true

  # 최대 10초 대기(정상 저장 시간 제공)
  for _ in {1..20}; do
    sleep 0.5
    kill -0 "$BAG_PID" 2>/dev/null || return 0
  done

  # 아직 살아있으면 TERM으로 정리(드물게 필요)
  echo "[WARN] Still running; sending SIGTERM..."
  kill -TERM -"$PGID" 2>/dev/null || true
  wait "$BAG_PID" 2>/dev/null || true
}

# 터미널 닫힘(SIGHUP), 외부 종료(TERM), 사용자가 Ctrl+C(INT), 스크립트 종료(EXIT) 모두 처리
trap cleanup HUP TERM INT EXIT

# 5) ros2 bag 종료까지 대기
wait "$BAG_PID"

