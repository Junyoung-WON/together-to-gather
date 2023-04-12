from flask import Flask, request, jsonify, make_response
from flask_jwt_extended import JWTManager, create_access_token, jwt_required, get_jwt_identity
from werkzeug.security import generate_password_hash, check_password_hash
import datetime

import config
import sql

app = Flask(__name__)

app.config['JWT_SECRET_KEY'] = config.jwt_key

jwt = JWTManager(app)

@app.route("/register", methods=['POST'])
def register():
    json = request.get_json()
    sql.register(json['email'], generate_password_hash(json['passwd']))
    return jsonify(success=True)

@app.route("/login", methods=['POST'])
def login():
    json = request.get_json()
    email = json['email']
    passwd = json['passwd']

    if not email or not passwd:
        return make_response(jsonify(message='Email and password required'), 400)
    
    # 존재하지 않는 email 예외처리 필요

    result = sql.login(email)[0]
    if result and check_password_hash(result[1], passwd):
        access_token = create_access_token(identity=result[0], expires_delta=datetime.timedelta(days=1))
        return jsonify(access_token=access_token)
    else:
        return make_response(jsonify(message='Invalid email or password'), 401)

@app.route('/jwt_test', methods=['GET'])
@jwt_required()
def jwt_test():
    current_user_id = get_jwt_identity()
    print(current_user_id)

    return f"hello! id={current_user_id}"

if __name__ == "__main__":
    app.run(host="0.0.0.0", debug=True, port=5000)