#!/usr/bin/env bash
# Сборка scaletestapp для linux/arm64 (Apple Silicon Minikube) и загрузка в Minikube.
# Репозиторий: https://github.com/Yandex-Practicum/scaletestapp

set -e
IMAGE_NAME="scaletestapp:arm64"

echo "Сборка образа для linux/arm64..."
docker build --platform linux/arm64 -t "$IMAGE_NAME" .

echo "Загрузка образа в Minikube..."
minikube image load "$IMAGE_NAME"

echo "Готово. Образ $IMAGE_NAME загружен в Minikube."
echo "Примените deployment с образом $IMAGE_NAME и imagePullPolicy: IfNotPresent."
