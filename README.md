# Итоговое задание по модулю 3 - MongoDB Sharding

## Генерация данных для таблиц

Перед запуском проекта необходимо сгенерировать данные

```bash
make generate
```

---

## Запуск проекта

```bash
make restart
```

Что делает:
- поднимает MongoDB кластер
- инициализирует шардинг
- загружает сгенерированные данные

---

## CLI интерфейс

```bash
make cli
```

---

## Нагрузочное тестирование

```bash
make benchmark
```

## Отчет

https://docs.google.com/document/d/1Lfc3EbW2oXeqivP-J-M4L9wgTHsiL2lsQofUIDoqguA/edit?usp=sharing