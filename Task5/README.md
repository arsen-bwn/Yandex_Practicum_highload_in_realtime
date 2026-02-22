# Задание 5. Проектирование GraphQL API (client-info)

## Анализ REST API (Swagger)

По контракту сервиса управления клиентскими данными:

| Операция REST | Описание | Ресурс |
|---------------|----------|--------|
| `GET /v1/clients/{id}` | Информация о клиенте по ID | Client |
| `GET /v1/clients/{id}/documents` | Список документов клиента | Document[] |
| `GET /v1/clients/{id}/relatives` | Родственники клиента | Relative[] |

**Сущности (definitions):**

- **Client:** id, name, age  
- **Document:** id, type, number, issueDate, expiryDate  
- **Relative:** id, relationType, name, age  

Проблема REST: в одном сценарии нужны, например, клиент и документы — два запроса и лишний RPS. Один ресурс «всё о клиенте» при объёме карточки (сотни полей) даёт overfetching и медленный ответ.

## Решение: GraphQL

Один вход в API — запрос `client(id)`. Клиент представлен типом с полями базовой карточки и опциональными вложенными списками `documents` и `relatives`. Клиент запрашивает только нужные поля и вложенности в одном запросе.

**Соответствие операциям:**

- `GET /clients/{id}` → `query { client(id: "…") { id name age } }`
- `GET /clients/{id}/documents` → `query { client(id: "…") { id documents { id type number issueDate expiryDate } } }`
- `GET /clients/{id}/relatives` → `query { client(id: "…") { id relatives { id relationType name age } } }`
- Один сценарий (клиент + документы + родственники) → один запрос с нужными полями и вложенностями.

Расширение: при реальном объёме карточки (сотни атрибутов) в тип `Client` добавляют дополнительные поля (контакты, адрес, предпочтения и т.д.). Клиент по-прежнему запрашивает только нужные поля — без overfetching и без множества отдельных REST-ресурсов.

## Файлы

- **client-info.graphqls** — схема GraphQL (типы Client, Document, Relative и запрос `client(id)`).
