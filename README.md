# ДЗ-1. Введение в Data Engineering

## 1. Источник данных

Open-Meteo Historical Weather API (REST API).

Endpoint:
https://archive-api.open-meteo.com/v1/archive

Исторические ежедневные данные о погоде
в Москве, Париже и Берлине за 2025 год.

Объем: 1095 записей (365 дней × 3 города).

Источник выбран из-за открытого доступа,
структурированного JSON и возможности
получать данные без API-ключа.

### Схема источника

| Поле | Тип | Описание |
|---|---|---|
| time | string | Дата |
| temperature_2m_max | float | Максимальная температура, °C |
| temperature_2m_min | float | Минимальная температура, °C |
| precipitation_sum | float | Осадки, мм |

Пример структуры ответа API (условные значения):

```json
{
  "daily": {
    "time": ["2025-01-01"],
    "temperature_2m_max": [5.2],
    "temperature_2m_min": [1.3],
    "precipitation_sum": [0.5]
  }
}
```

## 2. Целевая таблица stg.weather

| Поле | Тип |
|---|---|
| city | TEXT |
| weather_date | DATE |
| temperature_max | NUMERIC(5,2) |
| temperature_min | NUMERIC(5,2) |
| precipitation_mm | NUMERIC(8,2) |
| loaded_at | TIMESTAMP |

Первичный ключ: city + weather_date.

## 3. Архитектура

```mermaid
flowchart TD
    A[Open-Meteo REST API] --> B[Extract: Requests]
    B --> C[Transform: Pandas]
    C --> D[Load: Psycopg2]
    D --> E[PostgreSQL 15 / Docker]
    E --> F[SQL validation]
```

ETL включает извлечение JSON, преобразование
типов, проверку полноты и качества данных,
пакетную загрузку в PostgreSQL.

Реализованы логирование, обработка ошибок,
повторные HTTP-запросы при временных сбоях
и транзакционная загрузка.

## 4. Инструкция по запуску

```bash
git clone https://github.com/slavnayadiana/DE-homework-1.git
cd DE-homework-1
cp .env.example .env
docker compose up -d
docker compose ps
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
jupyter nbconvert --to notebook --execute --inplace notebooks/etl.ipynb
```

Проверка результата:

```bash
docker compose exec postgres psql -U de_user -d weather_db -c "SELECT COUNT(*) FROM stg.weather;"
```

## 5. Результаты

Первый запуск: 1095 строк.
Повторный запуск: 1095 строк.

Фактический результат SQL:

```text
 count
-------
  1095
(1 row)
```

Идемпотентность подтверждена.
ON CONFLICT DO NOTHING предотвращает дубли.

Результаты выполнения и первые пять записей
сохранены в notebooks/etl.ipynb.

## 6. Что можно улучшить

- Автоматизировать запуск через Apache Airflow.
- Добавить инкрементальную загрузку.
- Расширить список городов и погодных показателей.
- Добавить автоматические тесты качества данных.
