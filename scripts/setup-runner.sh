#!/bin/bash
# Ставит раннер GitHub Actions на машину control.
# Раннер сам забирает задания у GitHub, поэтому входящие подключения к кластеру не нужны.
# Запуск: bash setup-runner.sh (токен: GitHub → Settings → Actions → Runners → New self-hosted runner)
set -euo pipefail

REPO_URL="https://github.com/Gleb-Matveev/Devops"
DIR=/opt/actions-runner

read -rsp "Токен раннера: " TOKEN < /dev/tty
echo

# Отдельный пользователь без sudo
id runner &>/dev/null || sudo useradd -m -s /bin/bash runner
sudo install -d -o runner -g runner -m 700 /home/runner/.kube
sudo install -o runner -g runner -m 600 /etc/rancher/k3s/k3s.yaml /home/runner/.kube/config

if [ ! -x "$DIR/config.sh" ]; then
  LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/actions/runner/releases/latest)
  VERSION=${LATEST##*/v}
  echo "Скачиваю раннер $VERSION"
  sudo install -d -o runner -g runner "$DIR"
  curl -fsSL "https://github.com/actions/runner/releases/download/v$VERSION/actions-runner-linux-x64-$VERSION.tar.gz" \
    | sudo -u runner tar xz -C "$DIR"
fi

cd "$DIR"
sudo ./bin/installdependencies.sh > /dev/null
sudo -u runner ./config.sh --unattended --replace --url "$REPO_URL" --token "$TOKEN" --name control --labels k3s
[ -f .service ] || sudo ./svc.sh install runner
sudo ./svc.sh start
echo "Готово: раннер control запущен"
