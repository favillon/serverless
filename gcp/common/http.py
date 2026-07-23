import json

CORS = {
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type",
}


def options_response():
    return ("", 204, CORS)


def json_response(data, status=200):
    return (json.dumps(data, default=str), status, {"Content-Type": "application/json", **CORS})
