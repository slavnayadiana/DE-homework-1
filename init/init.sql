CREATE SCHEMA IF NOT EXISTS stg;

CREATE TABLE IF NOT EXISTS stg.weather (
    city TEXT NOT NULL,
    weather_date DATE NOT NULL,
    temperature_max NUMERIC(5,2),
    temperature_min NUMERIC(5,2),
    precipitation_mm NUMERIC(8,2),
    loaded_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (city, weather_date)
);
