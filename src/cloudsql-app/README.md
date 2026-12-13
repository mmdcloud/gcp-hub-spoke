# Cloud SQL Flask CRUD App (`vpc1` spoke -> `cloudsql-spoke`)

Simple Flask REST CRUD service deployed on `connectivity-instance1` in `vpc1`, connecting over the Network Connectivity Center (NCC) hub to Cloud SQL (MySQL 8.0) in `cloudsql-spoke`.

## Endpoints

| Method | Path | Description |
|---|---|---|
| `GET` | `/` | Service metadata & DB host info |
| `GET` | `/health` | Verifies Cloud SQL connectivity (`SELECT 1`) |
| `GET` | `/items` | List all items |
| `POST` | `/items` | Create an item (`{"name": "...", "description": "..."}`) |
| `GET` | `/items/<id>` | Get a single item |
| `PUT` | `/items/<id>` | Update an item |
| `DELETE` | `/items/<id>` | Delete an item |

## Environment Variables

| Variable | Default | Description |
|---|---|---|
| `DB_HOST` | *(required)* | Cloud SQL private IP (`module.db.db_ip_address`) |
| `DB_PORT` | `3306` | MySQL port |
| `DB_NAME` | `db-instance` | Database name |
| `DB_USER` | *(required)* | Database user |
| `DB_PASSWORD` | *(required)* | Database password |
| `PORT` | `5000` | HTTP listen port (`80` on `connectivity-instance1`) |

## Example `curl` Tests

```bash
# Health check
curl http://<instance1_ip>/health

# Create
curl -X POST http://<instance1_ip>/items \
  -H "Content-Type: application/json" \
  -d '{"name": "ncc-test", "description": "vpc1 to cloudsql"}'

# List
curl http://<instance1_ip>/items

# Get one
curl http://<instance1_ip>/items/1

# Update
curl -X PUT http://<instance1_ip>/items/1 \
  -H "Content-Type: application/json" \
  -d '{"name": "ncc-test-updated", "description": "updated via flask"}'

# Delete
curl -X DELETE http://<instance1_ip>/items/1
```
