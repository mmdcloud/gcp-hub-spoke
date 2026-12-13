import os
import threading
from contextlib import contextmanager

import pymysql
from flask import Flask, jsonify, request
from pymysql.cursors import DictCursor

app = Flask(__name__)

_schema_lock = threading.Lock()
_schema_initialized = False


def get_db_config():
    return {
        "host": os.environ.get("DB_HOST", ""),
        "port": int(os.environ.get("DB_PORT", "3306")),
        "user": os.environ.get("DB_USER", ""),
        "password": os.environ.get("DB_PASSWORD", ""),
        "database": os.environ.get("DB_NAME", "db-instance"),
        "cursorclass": DictCursor,
        "connect_timeout": 5,
        "read_timeout": 10,
        "write_timeout": 10,
        "autocommit": False,
    }


@contextmanager
def get_connection():
    cfg = get_db_config()
    if not cfg["host"] or not cfg["user"]:
        raise RuntimeError("DB_HOST and DB_USER environment variables must be set")
    conn = pymysql.connect(**cfg)
    try:
        yield conn
    finally:
        conn.close()


def ensure_schema():
    global _schema_initialized
    if _schema_initialized:
        return
    with _schema_lock:
        if _schema_initialized:
            return
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    CREATE TABLE IF NOT EXISTS items (
                        id INT AUTO_INCREMENT PRIMARY KEY,
                        name VARCHAR(255) NOT NULL,
                        description TEXT,
                        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
                    )
                    """
                )
            conn.commit()
        _schema_initialized = True


@app.route("/", methods=["GET"])
def index():
    return jsonify(
        {
            "service": "cloudsql-flask-crud",
            "spoke": "vpc1",
            "db_host": os.environ.get("DB_HOST", "unset"),
            "db_name": os.environ.get("DB_NAME", "unset"),
            "endpoints": [
                "GET /health",
                "GET /items",
                "POST /items",
                "GET /items/<id>",
                "PUT /items/<id>",
                "DELETE /items/<id>",
            ],
        }
    )


@app.route("/health", methods=["GET"])
def health():
    try:
        ensure_schema()
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT 1 AS ok")
                row = cur.fetchone()
        return jsonify({"status": "healthy", "database": "connected", "result": row}), 200
    except Exception as exc:
        return jsonify({"status": "unhealthy", "database": "error", "error": str(exc)}), 503


@app.route("/items", methods=["GET"])
def list_items():
    ensure_schema()
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT id, name, description, created_at, updated_at FROM items ORDER BY id DESC")
            rows = cur.fetchall()
    return jsonify({"items": rows}), 200


@app.route("/items", methods=["POST"])
def create_item():
    data = request.get_json(silent=True) or {}
    name = (data.get("name") or "").strip()
    description = data.get("description", "")
    if not name:
        return jsonify({"error": "'name' is required"}), 400

    ensure_schema()
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                "INSERT INTO items (name, description) VALUES (%s, %s)",
                (name, description),
            )
            item_id = cur.lastrowid
            conn.commit()
            cur.execute(
                "SELECT id, name, description, created_at, updated_at FROM items WHERE id = %s",
                (item_id,),
            )
            item = cur.fetchone()
    return jsonify(item), 201


@app.route("/items/<int:item_id>", methods=["GET"])
def get_item(item_id):
    ensure_schema()
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                "SELECT id, name, description, created_at, updated_at FROM items WHERE id = %s",
                (item_id,),
            )
            item = cur.fetchone()
    if not item:
        return jsonify({"error": "Item not found"}), 404
    return jsonify(item), 200


@app.route("/items/<int:item_id>", methods=["PUT"])
def update_item(item_id):
    data = request.get_json(silent=True) or {}
    if "name" not in data and "description" not in data:
        return jsonify({"error": "Provide 'name' and/or 'description'"}), 400

    ensure_schema()
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                "SELECT id, name, description FROM items WHERE id = %s",
                (item_id,),
            )
            existing = cur.fetchone()
            if not existing:
                return jsonify({"error": "Item not found"}), 404

            new_name = (data.get("name", existing["name"]) or "").strip()
            if not new_name:
                return jsonify({"error": "'name' cannot be empty"}), 400
            new_description = data.get("description", existing["description"])

            cur.execute(
                "UPDATE items SET name = %s, description = %s WHERE id = %s",
                (new_name, new_description, item_id),
            )
            conn.commit()
            cur.execute(
                "SELECT id, name, description, created_at, updated_at FROM items WHERE id = %s",
                (item_id,),
            )
            updated = cur.fetchone()
    return jsonify(updated), 200


@app.route("/items/<int:item_id>", methods=["DELETE"])
def delete_item(item_id):
    ensure_schema()
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("DELETE FROM items WHERE id = %s", (item_id,))
            deleted = cur.rowcount
            conn.commit()
    if deleted == 0:
        return jsonify({"error": "Item not found"}), 404
    return jsonify({"deleted": True, "id": item_id}), 200


@app.errorhandler(Exception)
def handle_exception(exc):
    return jsonify({"error": str(exc)}), 500


if __name__ == "__main__":
    port = int(os.environ.get("PORT", "5000"))
    app.run(host="0.0.0.0", port=port)
