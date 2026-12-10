module.exports = { apps: [{
  name: "audiobookshelf",
  script: "/data/data/com.termux/files/home/abs/abs-pm2.sh",
  cwd: "/data/data/com.termux/files/home/audiobookshelf",
  interpreter: "none",
  autorestart: true,
  restart_delay: 5000,
  kill_timeout: 10000
}]};
