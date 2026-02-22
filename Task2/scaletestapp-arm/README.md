# Сборка scaletestapp для arm64 (Apple Silicon)

Исходный репозиторий: [Yandex-Practicum/scaletestapp](https://github.com/Yandex-Practicum/scaletestapp).

Сборка нужна, если образ из ghcr.io недоступен или не собран для linux/arm64.

## Сборка и загрузка в Minikube

```bash
cd Task2/scaletestapp-arm
chmod +x build.sh
./build.sh
```

Скрипт собирает образ для `linux/arm64`, тегирует как `scaletestapp:arm64` и загружает в Minikube через `minikube image load`.

## Использование в Task2

После сборки примените Deployment с локальным образом. В корне Task2 лежит вариант манифеста `deployment-arm64.yaml`, либо в основном `deployment.yaml` укажите образ `scaletestapp:arm64` и `imagePullPolicy: IfNotPresent`, затем:

```bash
kubectl apply -f ../deployment-arm64.yaml
# или обновить основной deployment и применить его
kubectl rollout restart deployment/scaletestapp
```
