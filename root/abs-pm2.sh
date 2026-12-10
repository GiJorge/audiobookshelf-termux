#!/data/data/com.termux/files/usr/bin/bash
# Runs ABS as root and lets PM2 stop it cleanly.
H=/data/data/com.termux/files/home
PIDFILE=$H/abs/abs.pid
stop_abs() {
  su -c "[ -f $PIDFILE ] && kill \$(cat $PIDFILE) 2>/dev/null; sleep 3; [ -f $PIDFILE ] && kill -9 \$(cat $PIDFILE) 2>/dev/null; rm -f $PIDFILE"
}
trap 'stop_abs; exit 0' INT TERM
stop_abs
su -M -c "echo \$\$ > $PIDFILE; exec $H/abs/start-root.sh" &
wait $!
