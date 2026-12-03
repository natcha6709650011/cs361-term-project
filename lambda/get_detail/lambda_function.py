import json
import os
import time
import pymysql

_connection = None
_requests = 0


def discard_connection():
    global _connection
    old, _connection = _connection, None
    if old is not None:
        try:
            old.close()
        except Exception:
            pass


def get_connection():
    global _connection
    if _connection is not None:
        try:
            _connection.ping(reconnect=False)
            return _connection, True
        except (pymysql.MySQLError, OSError):
            discard_connection()

    _connection = pymysql.connect(
        host=os.environ["DB_HOST"],
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASSWORD"],
        database=os.environ["DB_NAME"],
        port=int(os.environ["DB_PORT"]),
        cursorclass=pymysql.cursors.DictCursor,
        autocommit=True,
        connect_timeout=5,
        read_timeout=5,
        write_timeout=5,
        init_command="SET SESSION wait_timeout = 30",
    )
    return _connection, False


def response(status, body):
    return {
        "statusCode": status,
        "headers": {
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*"
        },
        "body": json.dumps(body, ensure_ascii=False, default=str)
    }


def lambda_handler(event, context):
    global _requests
    _requests += 1
    room_number = ((event or {}).get("pathParameters") or {}).get("room_number")
    if not room_number:
        return response(400, {"error": "room_number is required"})

    sql = """
        SELECT
                            r.room_id,
                            r.room_number,
                            rt.room_type_id,
                            rt.type_name AS room_type,
                            r.floor,
                            r.capacity,
                            r.caretaker_name,
                            r.image_url,
                            r.amenities_json,
                            r.is_partitionable,
                            r.is_permanent_locked,
                            r.is_active,
                            r.is_bookable,
                            r.created_at
                        FROM rooms r
                        JOIN room_types rt
                            ON r.room_type_id = rt.room_type_id
                        WHERE r.room_number = %s
                        LIMIT 1
    """

    for attempt in range(2):
        try:
            started = time.perf_counter()
            connection, reused = get_connection()
            connected = time.perf_counter()

            with connection.cursor() as cursor:
                cursor.execute(sql, (room_number,))
                executed = time.perf_counter()
                rows = cursor.fetchone()
            fetched = time.perf_counter()

            result = response(200, rows) if rows else response(404, {"error": "Room not found"})
            finished = time.perf_counter()

            if not reused or attempt or _requests % 50 == 0:
                print(json.dumps({
                    "event": "room_perf",
                    "function": "get_detail",
                    "reused": reused,
                    "attempt": attempt + 1,
                    "connect_ms": round((connected - started) * 1000, 3),
                    "execute_ms": round((executed - connected) * 1000, 3),
                    "fetch_ms": round((fetched - executed) * 1000, 3),
                    "serialize_ms": round((finished - fetched) * 1000, 3),
                    "total_ms": round((finished - started) * 1000, 3)
                }))
            return result

        except Exception as error:
            discard_connection()
            # Retrying a read-only SELECT is safe; never retry writes here.
            if (attempt == 0 and isinstance(error, pymysql.err.OperationalError)
                    and error.args and error.args[0] in (2006, 2013)):
                print("room_perf: retry after disconnected read")
                continue
            print("Room read failed:", type(error).__name__)
            return response(500, {"error": "Internal server error"})
