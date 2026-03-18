import time
import random
from pymongo import MongoClient

client = MongoClient("mongodb://localhost:27017")
db = client["university"]

N_READ = 10000
N_INSERT = 10000
N_AGG = 5000


def benchmark_read():
    start = time.time()

    for _ in range(N_READ):
        sid = f"S{random.randint(0, 50000)}"
        db.students.find_one({"_id": sid})

    end = time.time()
    return end - start


def benchmark_insert():
    start = time.time()

    for i in range(N_INSERT):
        db.students.insert_one(
            {"_id": f"bench_{i}", "firstName": "Test", "lastName": "User"}
        )

    end = time.time()
    return end - start


def benchmark_aggregation():
    start = time.time()

    for _ in range(N_AGG):
        sid = f"S{random.randint(0, 50000)}"
        list(
            db.marks.aggregate(
                [
                    {"$match": {"studentId": sid}},
                    {"$group": {"_id": None, "avg": {"$avg": "$mark"}}},
                ]
            )
        )

    end = time.time()
    return end - start


def print_result(name, total_time, operations):
    print(f"\n{name}")
    print(f"Total time: {total_time:.2f}s")
    print(f"Avg time: {total_time / operations:.6f}s")
    print(f"Ops/sec: {operations / total_time:.2f}")


if __name__ == "__main__":
    print("Running benchmark...")

    read_time = benchmark_read()
    print_result("READ", read_time, N_READ)

    insert_time = benchmark_insert()
    print_result("INSERT", insert_time, N_INSERT)

    agg_time = benchmark_aggregation()
    print_result("AGGREGATION", agg_time, N_AGG)
