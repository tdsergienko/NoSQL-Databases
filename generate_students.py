import json
import random

N = 100000

first_names = ["Alice", "Bob", "Charlie", "David", "Emma", "Olivia", "Liam", "Noah"]
last_names = ["Smith", "Johnson", "Brown", "Williams", "Jones", "Miller"]

data = []

for i in range(N):
    data.append(
        {
            "_id": f"S{i}",
            "firstName": random.choice(first_names),
            "lastName": random.choice(last_names),
        }
    )

random.shuffle(data)

with open("big_students.json", "w") as f:
    json.dump(data, f)

print(f"Generated {N} students")
