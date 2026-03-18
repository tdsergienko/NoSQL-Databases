import json
import random

N = 200000
S = 100000

base = [
    {"mark": 5, "courseId": "C1", "studentId": "S1", "teacherId": "T1", "taskId": "T1"},
    {"mark": 4, "courseId": "C1", "studentId": "S1", "teacherId": "T1", "taskId": "T2"},
    {"mark": 3, "courseId": "C1", "studentId": "S1", "teacherId": "T1", "taskId": "T3"},
    {"mark": 4, "courseId": "C1", "studentId": "S2", "teacherId": "T1", "taskId": "T4"},
    {"mark": 3, "courseId": "C1", "studentId": "S2", "teacherId": "T1", "taskId": "T5"},
    {"mark": 5, "courseId": "C1", "studentId": "S2", "teacherId": "T1", "taskId": "T6"},
]

data = []
counter = 0

for i in range(N):
    for row in base:
        doc = row.copy()
        doc["mark"] = random.randint(2, 5)
        doc["studentId"] = f"S{i % S}"
        doc["_id"] = f"M{counter}"
        counter += 1

        data.append(doc)

with open("big_marks.json", "w") as f:
    json.dump(data, f)

print(f"Generated {len(data)} marks")
