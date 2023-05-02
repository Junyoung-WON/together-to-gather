from flask import Flask
from flask_jwt_extended import JWTManager

import config
import user

app = Flask(__name__)
app.config['JWT_SECRET_KEY'] = config.jwt_key
jwt = JWTManager(app)
app.register_blueprint(user.blue_user)


if __name__ == "__main__":
    app.run(host="0.0.0.0", debug=True, port=5000)