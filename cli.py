from pymongo import MongoClient

client = MongoClient("mongodb://localhost:27017")
db = client["university"]


def create_student():
    sid = input("Student ID: ")
    fname = input("First name: ")
    lname = input("Last name: ")

    db.students.insert_one({"_id": sid, "firstName": fname, "lastName": lname})
    print("✔ Student created")


def create_course():
    cid = input("Course ID: ")
    title = input("Title: ")
    teacher = input("Teacher ID: ")

    db.courses.insert_one(
        {
            "_id": cid,
            "title": title,
            "teacherId": teacher,
            "year": 2026,
            "semester": 1,
            "format": "online",
        }
    )
    print("✔ Course created")


def enroll_student():
    sid = input("Student ID: ")
    cid = input("Course ID: ")

    db.studentCourse.insert_one(
        {"_id": f"{sid}_{cid}", "studentId": sid, "courseId": cid}
    )
    print("✔ Student enrolled")


def assign_mark():
    sid = input("Student ID: ")
    cid = input("Course ID: ")
    tid = input("Teacher ID: ")
    task = input("Task ID: ")
    mark = int(input("Mark (1-5): "))

    db.marks.insert_one(
        {
            "_id": f"{sid}_{task}",
            "studentId": sid,
            "courseId": cid,
            "teacherId": tid,
            "taskId": task,
            "mark": mark,
        }
    )
    print("✔ Mark assigned")


def find_student():
    sid = input("Student ID: ")
    s = db.students.find_one({"_id": sid})
    print(s)


def get_student_courses():
    sid = input("Student ID: ")

    links = list(db.studentCourse.find({"studentId": sid}))
    course_ids = [l["courseId"] for l in links]

    courses = db.courses.find({"_id": {"$in": course_ids}})

    print("Courses:")
    for c in courses:
        print(c)


def get_student_marks():
    sid = input("Student ID: ")

    marks = db.marks.find({"studentId": sid})

    print("Marks:")
    for m in marks:
        print(m)


def avg_grade():
    sid = input("Student ID: ")

    pipeline = [
        {"$match": {"studentId": sid}},
        {"$group": {"_id": None, "avg": {"$avg": "$mark"}}},
    ]

    res = list(db.marks.aggregate(pipeline))

    if res:
        print(f"Average grade: {res[0]['avg']:.2f}")
    else:
        print("No data")


# --- MENU ---
def menu():
    while True:
        print("\n--- MENU ---")
        print("1. Add student")
        print("2. Add course")
        print("3. Enroll student")
        print("4. Assign mark")
        print("5. Find student")
        print("6. Student courses")
        print("7. Student marks")
        print("8. Average grade")
        print("0. Exit")

        choice = input("> ")

        if choice == "1":
            create_student()
        elif choice == "2":
            create_course()
        elif choice == "3":
            enroll_student()
        elif choice == "4":
            assign_mark()
        elif choice == "5":
            find_student()
        elif choice == "6":
            get_student_courses()
        elif choice == "7":
            get_student_marks()
        elif choice == "8":
            avg_grade()
        elif choice == "0":
            break
        else:
            print("Invalid option")


if __name__ == "__main__":
    menu()
