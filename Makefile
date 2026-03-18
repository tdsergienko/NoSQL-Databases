.PHONY: up down restart init import cli logs clean generate mongosh benchmark

up:
	docker compose up -d

down:
	docker compose down -v

restart:
	$(MAKE) down
	$(MAKE) up
	sleep 5
	$(MAKE) init
	sleep 5
	$(MAKE) import

init:
	bash init.sh

import:
	bash import.sh

cli:
	python cli.py

generate:
	python generate_students.py
	python generate_marks.py
	python generate_students_course.py

benchmark:
	python benchmark.py

mongosh:
	docker exec -it mongos mongosh

logs:
	docker compose logs -f

clean:
	docker compose down -v