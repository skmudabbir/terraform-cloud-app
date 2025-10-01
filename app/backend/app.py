
import os
import pymysql
from flask import Flask, jsonify, request
from flask_cors import CORS
from dotenv import load_dotenv

load_dotenv()

DB_HOST = os.getenv("DB_HOST", "db")
DB_USER = os.getenv("DB_USER", "bookuser")
DB_PASS = os.getenv("DB_PASS", "bookpass")
DB_NAME = os.getenv("DB_NAME", "bookdb")
DB_PORT = int(os.getenv("DB_PORT", "3306"))

def get_conn():
    return pymysql.connect(
        host=DB_HOST, user=DB_USER, password=DB_PASS,
        database=DB_NAME, port=DB_PORT,
        cursorclass=pymysql.cursors.DictCursor, autocommit=True
    )

app = Flask(__name__)
CORS(app)

@app.route("/api/healthz", methods=["GET"])
def healthz():
    try:
        conn = get_conn()
        with conn.cursor() as cur:
            cur.execute("SELECT 1 as ok")
            _ = cur.fetchone()
        return jsonify({"status": "ok"}), 200
    except Exception as e:
        return jsonify({"status": "error", "error": str(e)}), 500

@app.route("/api/books", methods=["GET"])
def get_books():
    try:
        conn = get_conn()
        with conn.cursor() as cur:
            cur.execute("SELECT id, name, author, price, created_at FROM books ORDER BY id DESC")
            rows = cur.fetchall()
        return jsonify(rows), 200
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route("/api/books", methods=["POST"])
def add_book():
    if not request.is_json:
        return jsonify({"error": "JSON body required"}), 400
    payload = request.get_json()
    name = payload.get("name")
    author = payload.get("author")
    price = payload.get("price")
    if not (name and author and price is not None):
        return jsonify({"error": "Missing one of: name, author, price"}), 400
    try:
        conn = get_conn()
        with conn.cursor() as cur:
            cur.execute(
                "INSERT INTO books (name, author, price) VALUES (%s, %s, %s)",
                (name, author, price)
            )
            cur.execute("SELECT LAST_INSERT_ID() as id")
            new_id = cur.fetchone()["id"]
        return jsonify({"id": new_id, "name": name, "author": author, "price": price}), 201
    except Exception as e:
        return jsonify({"error": str(e)}), 500

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
