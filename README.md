# architecture-insuretech

Решения заданий по архитектуре приложения InsureTech.  
Каждое задание в отдельной директории: Task1 — Task5.

## Задания

- **[Task1](Task1/)** — технологическая архитектура to-be: две зоны, K8s, балансировка, PostgreSQL Primary/Replica, CDN; схема и обоснование в README.
- **[Task2](Task2/)** — динамическое масштабирование (HPA): манифесты K8s, metrics-server, нагрузочное тестирование (Locust), проверка автомасштабирования.
- **[Task3](Task3/)** — переход на Event-Driven архитектуру: анализ проблем и рисков (problems-and-risks.md), обновлённая C4-диаграмма с Message Broker (Kafka), event streaming для продуктов/тарифов и оформленных страховок, Transactional Outbox.
- **[Task4](Task4/)** — проектирование продажи ОСАГО: сервис osago-aggregator, REST + Kafka + SSE, API для веб и core-app, паттерны отказоустойчивости (Timeout, Retry, Circuit Breaker, Rate Limiter) на схеме.
- **[Task5](Task5/)** — GraphQL API для client-info: анализ Swagger, эквивалентная схема GraphQL (типы Client, Document, Relative, запрос client(id)), один запрос вместо нескольких REST.

## Задание 2: сборка образа самостоятельно

Официальный образ тестового приложения (scaletestapp) в registry доступен только для **linux/amd64**. На компьютерах с **Apple Silicon (arm64)** образ по заданию не скачивается (ошибка «no matching manifest for linux/arm64» или «denied»), поэтому образ пришлось собрать самостоятельно из репозитория [Yandex-Practicum/scaletestapp](https://github.com/Yandex-Practicum/scaletestapp).

**Если у вас та же ситуация (нет образа для arm64), выполните:**

1. Запустить Minikube и включить metrics-server (см. Task2/README.md).
2. Собрать образ для arm64 и загрузить его в Minikube:
   ```bash
   cd Task2/scaletestapp-arm
   chmod +x build.sh
   ./build.sh
   ```
3. Применить Deployment с локальным образом:
   ```bash
   kubectl apply -f Task2/deployment-arm64.yaml
   ```
4. Применить Service и HPA, далее следовать инструкциям в Task2/README.md (URL сервиса, Locust, проверка HPA).

Подробное описание и устранение типичных ошибок — в Task2/README.md.
