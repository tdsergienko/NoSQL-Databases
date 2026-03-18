import json

N = 200000
S = 100000

base = [{"studentId": "S1", "courseId": "C1"}, {"studentId": "S1", "courseId": "C2"}]

data = []

for i in range(N):
    for j, row in enumerate(base):
        doc = row.copy()

        doc["studentId"] = f"S{i % S}"
        doc["_id"] = f"SC_{i}_{j}"

        data.append(doc)

with open("big_studentCourse.json", "w") as f:
    json.dump(data, f)

print(f"Generated {len(data)} studentCourse")
