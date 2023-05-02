from flask import Flask, request, jsonify, make_response
from flask_jwt_extended import JWTManager, create_access_token, jwt_required, get_jwt_identity
from werkzeug.security import generate_password_hash, check_password_hash
import datetime, requests

import config
import sql
import user

app = Flask(__name__)
app.config['JWT_SECRET_KEY'] = config.jwt_key
jwt = JWTManager(app)
app.register_blueprint(user.blue_user)


if __name__ == "__main__":
    app.run(host="0.0.0.0", debug=True, port=5000)