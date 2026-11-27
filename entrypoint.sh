#!/bin/sh
# Xvfb screen -> x11vnc -> noVNC/websockify on :6080. UNICAS_BOOT picks the desktop:
#   modern            DOS: Modern Edition at $DOS_SIZE (UNICAS_BOOT=modern)
#   classic (default) the Python UniCAS shell in an 80x25 xterm at 800x500
# The desktop restarts whenever it exits (Shut Down and Restart both land here).
UNICAS_BOOT=${UNICAS_BOOT:-classic}
rm -f /tmp/.X0-lock /tmp/.X11-unix/X0
if [ "$UNICAS_BOOT" = classic ]; then geom=800x500; else geom=${DOS_SIZE:-1280x800}; fi
Xvfb :0 -screen 0 "${geom}x24" -nolisten tcp &
sleep 1
x11vnc -display :0 -forever -shared -nopw -localhost -rfbport 5900 -quiet &
websockify --web /usr/share/novnc 6080 localhost:5900 &
while true; do
  if [ "$UNICAS_BOOT" = classic ]; then
    xterm -fn 10x20 -bg black -fg '#c0c0c0' -geometry 80x25+0+0 -b 0 -bw 0 \
      +sb -cr '#c0c0c0' -e python3 /opt/unicas/unicas.py
  else
    /opt/unicas/dos --size "$geom"
    echo "dos exited with status $?" >&2
  fi
  sleep 1
done
