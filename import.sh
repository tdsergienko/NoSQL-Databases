#!/bin/bash

CONTAINER="mongos"
DB="university"

echo "=== Creating database and collections with schema ==="

docker exec -i $CONTAINER mongosh <<EOF
use $DB;

db.dropDatabase();

db.createCollection("students", {
  validator: {
    \$jsonSchema: {
      bsonType: "object",
      required: ["firstName", "lastName"],
      properties: {
        firstName: { bsonType: "string" },
        lastName: { bsonType: "string" }
      }
    }
  }
});

db.createCollection("teachers", {
  validator: {
    \$jsonSchema: {
      bsonType: "object",
      required: ["firstName", "lastName"],
      properties: {
        firstName: { bsonType: "string" },
        lastName: { bsonType: "string" }
      }
    }
  }
});

db.createCollection("courses", {
  validator: {
    \$jsonSchema: {
      bsonType: "object",
      required: ["title", "year", "semester", "teacherId", "format"],
      properties: {
        title: { bsonType: "string" },
        description: { bsonType: "string" },
        year: { bsonType: "int" },
        semester: { bsonType: "int" },
        teacherId: { bsonType: "string" },
        format: { enum: ["online", "offline"] },
        extra: { bsonType: "object" }
      }
    }
  }
});

db.createCollection("tasks", {
  validator: {
    \$jsonSchema: {
      bsonType: "object",
      required: ["courseId", "weight", "type", "deadline"],
      properties: {
        courseId: { bsonType: "string" },
        weight: { bsonType: "double", minimum: 0, maximum: 1 },
        type: { enum: ["homework", "test", "exam"] },
        deadline: { bsonType: "date" }
      }
    }
  }
});

db.createCollection("marks", {
  validator: {
    \$jsonSchema: {
      bsonType: "object",
      required: ["mark", "courseId", "studentId", "teacherId", "taskId"],
      properties: {
        mark: { enum: [1, 2, 3, 4, 5] },
        courseId: { bsonType: "string" },
        studentId: { bsonType: "string" },
        teacherId: { bsonType: "string" },
        taskId: { bsonType: "string" }
      }
    }
  }
});

db.createCollection("studentCourse", {
  validator: {
    \$jsonSchema: {
      bsonType: "object",
      required: ["studentId", "courseId"],
      properties: {
        studentId: { bsonType: "string" },
        courseId: { bsonType: "string" }
      }
    }
  }
});

db.createCollection("teacherCourse", {
  validator: {
    \$jsonSchema: {
      bsonType: "object",
      required: ["teacherId", "courseId"],
      properties: {
        teacherId: { bsonType: "string" },
        courseId: { bsonType: "string" }
      }
    }
  }
});

EOF

echo "=== Copying JSON data into container ==="

declare -A collections=(
  ["students"]="big_students.json"
  ["teachers"]="teachers.json"
  ["courses"]="courses.json"
  ["tasks"]="tasks.json"
  ["marks"]="big_marks.json"
  ["studentCourse"]="big_studentCourse.json"
  ["teacherCourse"]="teacherCourse.json"
)

for collection in "${!collections[@]}"; do
  file=${collections[$collection]}
  echo "Copying $file..."
  docker cp $file $CONTAINER:/data/$file
done

echo "=== Importing JSON data ==="

for collection in "${!collections[@]}"; do
  file=${collections[$collection]}
  echo "Importing $collection..."
  docker exec -i $CONTAINER mongoimport \
    --db $DB \
    --collection $collection \
    --jsonArray \
    --file /data/$file
done

echo "=== Creating indexes ==="

docker exec -i $CONTAINER mongosh <<EOF
use $DB;

db.courses.createIndex({ year: 1, semester: 1 });
db.studentCourse.createIndex({ studentId: 1 });
db.studentCourse.createIndex({ courseId: 1 });
db.courses.createIndex({ teacherId: 1, year: 1, semester: 1 });
db.marks.createIndex({ studentId: 1, courseId: 1 });
db.marks.createIndex({ mark: 1, taskId: 1 });
db.tasks.createIndex({ courseId: 1, deadline: 1 });
db.tasks.createIndex({ _id: 1, type: 1 });
db.teacherCourse.createIndex({ teacherId: 1, courseId: 1 });

db.students.createIndex({ _id: "hashed" });
db.marks.createIndex({ studentId: "hashed" });
db.studentCourse.createIndex({ studentId: "hashed" });

EOF

echo "=== Enabling sharding ==="

docker exec -i $CONTAINER mongosh <<EOF
use $DB;

sh.enableSharding("$DB");

sh.shardCollection("$DB.students", { _id: "hashed" });
sh.shardCollection("$DB.marks", { studentId: "hashed" });
sh.shardCollection("$DB.studentCourse", { studentId: "hashed" });

EOF

echo "=== DONE. Database '$DB' is ready and sharded. ==="