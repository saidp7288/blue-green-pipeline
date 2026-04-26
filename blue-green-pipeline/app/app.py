"""
Simple Flask app used to demonstrate blue-green deployment.
Returns colour (blue/green), version, and Git commit in responses.
"""
import os
from flask import Flask, jsonify

app = Flask(__name__)

ENV_COLOUR  = os.environ.get("APP_COLOUR", "blue")
APP_VERSION = os.environ.get("APP_VERSION", "1.0.0")
GIT_COMMIT  = os.environ.get("GIT_COMMIT", "local")


@app.route("/")
def index():
    return jsonify({
        "message": f"Hello from the {ENV_COLOUR} environment!",
        "colour":  ENV_COLOUR,
        "version": APP_VERSION,
        "commit":  GIT_COMMIT
    })


@app.route("/health")
def health():
    """ALB health-check endpoint."""
    return jsonify({"status": "healthy", "colour": ENV_COLOUR}), 200


@app.route("/ready")
def ready():
    """Readiness probe for ECS task readiness."""
    return jsonify({"ready": True}), 200


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", 8080)))
