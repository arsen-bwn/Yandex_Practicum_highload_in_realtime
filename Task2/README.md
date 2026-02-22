# Задание 2. Динамическое масштабирование контейнеров

Deployment, Service и HPA для тестового приложения scaletestapp; масштабирование по утилизации памяти (цель 80%, max 10 реплик). Нагрузочный тест — Locust.

## Примечание!
Образ ссылка на который приводится в задании не поддерживает arm64 (только amd64). В связи с этим пришлось пересобирать образ локально

## Файлы в Task2

| Файл | Назначение |
|------|------------|
| `deployment.yaml` | Deployment (образ из registry по digest) |
| `deployment-arm64.yaml` | Deployment для локально собранного образа на arm64 |
| `service.yaml` | Service NodePort, порт 8080 |
| `hpa.yaml` | HPA: память 80%, min 1, max 10 реплик |
| `locustfile.py` | Сценарий Locust (GET / с паузой 1–5 сек) |
| `scaletestapp-arm/` | Сборка приложения для arm64: исходники, Dockerfile, `build.sh` |

## Требования

- Minikube, kubectl
- Python 3, Locust: `pip3 install locust`; запуск при отсутствии в PATH: `python3 -m locust -f locustfile.py`

## Порядок выполнения

1. **Кластер и metrics-server**
   ```bash
   minikube start
   minikube addons enable metrics-server
   ```
   Проверка метрик: `kubectl top pods -l app=scaletestapp`. Если «Metrics API not available» или под metrics-server в ImagePullBackOff (403 от registry.k8s.io):
   ```bash
   docker pull dyrnq/metrics-server:v0.8.0
   minikube image load dyrnq/metrics-server:v0.8.0
   kubectl set image deployment/metrics-server metrics-server=dyrnq/metrics-server:v0.8.0 -n kube-system
   kubectl rollout status deployment/metrics-server -n kube-system
   ```

2. **Приложение**  
   На arm64 (Apple Silicon) — сборка и деплой локального образа:
   ```bash
   cd Task2/scaletestapp-arm && chmod +x build.sh && ./build.sh
   kubectl apply -f Task2/deployment-arm64.yaml
   ```
   На amd64 — образ по digest: `kubectl apply -f Task2/deployment.yaml`.

3. **Service и HPA**
   ```bash
   kubectl apply -f Task2/service.yaml
   kubectl apply -f Task2/hpa.yaml
   ```

4. **Нагрузочный тест**
   - Туннель (терминал не закрывать): `minikube service scaletestapp --url`
   - Locust: `cd Task2 && python3 -m locust -f locustfile.py`. В браузере http://localhost:8089 — Host = URL из предыдущей команды, задать пользователей и hatch rate, запустить тест.
   - Наблюдение за масштабированием: `kubectl get hpa -w` и `kubectl get pods -l app=scaletestapp -w` или `minikube dashboard`.

## Демонстрация масштабирования

При утилизации памяти выше 80% HPA увеличивает число реплик (до 10). Ниже — скриншоты выполнения теста.

- Вывод HPA при росте реплик (1 → 2 → 3): [testload_terminal.png](testload_terminal.png)
- Дашборд Kubernetes: поды scaletestapp и Replica Set 2/2: [test_load_dashboard_metrics-server.png](test_load_dashboard_metrics-server.png)

Если утилизация не достигает 80%, можно временно снизить memory request:  
`kubectl patch deployment scaletestapp -p '{"spec":{"template":{"spec":{"containers":[{"name":"scaletestapp","resources":{"limits":{"memory":"30Mi"},"requests":{"memory":"10Mi"}}}]}}}}'`  





