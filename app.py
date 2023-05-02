from flask import Flask, jsonify, make_response
from flask_jwt_extended import JWTManager

from module import config
from module import user

app = Flask(__name__)
app.config['JWT_SECRET_KEY'] = config.jwt_key
jwt = JWTManager(app)

def register_blueprints():
    app.register_blueprint(user.blue_user)

if __name__ == "__main__":
    register_blueprints()
    app.run(host="0.0.0.0", debug=True, port=5000)