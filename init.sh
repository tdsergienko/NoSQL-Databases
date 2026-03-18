#!/bin/bash

set -e

echo "Waiting for Mongo containers to be ready..."

sleep 5

echo "Initializing config server replica set..."

docker exec -i configsvr mongosh --port 27019 <<EOF
rs.initiate({
  _id: "configReplSet",
  configsvr: true,
  members: [{ _id: 0, host: "configsvr:27019" }]
})
EOF

sleep 3

echo "🚀 Initializing shard1 replica set..."

docker exec -i shard1 mongosh --port 27018 <<EOF
rs.initiate({
  _id: "shard1ReplSet",
  members: [{ _id: 0, host: "shard1:27018" }]
})
EOF

sleep 3

echo "Initializing shard2 replica set..."

docker exec -i shard2 mongosh --port 27020 <<EOF
rs.initiate({
  _id: "shard2ReplSet",
  members: [{ _id: 0, host: "shard2:27020" }]
})
EOF

sleep 5

echo "Adding shards to mongos..."

docker exec -i mongos mongosh <<EOF
sh.addShard("shard1ReplSet/shard1:27018")
sh.addShard("shard2ReplSet/shard2:27020")
EOF

sleep 2

echo "Setting chunk size to 1MB..."

docker exec -i mongos mongosh <<EOF
use config
db.settings.updateOne(
  { _id: "chunksize" },
  { \$set: { value: 1 } },
  { upsert: true }
)
EOF

echo "Starting balancer..."

docker exec -i mongos mongosh <<EOF
sh.startBalancer()
EOF

sleep 2

echo "Checking cluster status..."

docker exec -i mongos mongosh <<EOF
sh.status()
EOF

echo "Sharding cluster initialized successfully!"