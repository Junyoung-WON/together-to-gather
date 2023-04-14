from flask import Flask, request, jsonify, make_response
from flask_jwt_extended import JWTManager, create_access_token, jwt_required, get_jwt_identity
from werkzeug.security import generate_password_hash, check_password_hash
import datetime, requests

import config
import sql

app = Flask(__name__)

app.config['JWT_SECRET_KEY'] = config.jwt_key

jwt = JWTManager(app)

@app.route("/oauth", methods=['GET'])
def oauth():
    access_token = request.headers.get('Authorization')
    print(access_token)
    kakao_info_api = 'https://kapi.kakao.com/v2/user/me'
    response = requests.get(kakao_info_api, headers={'Authorization': f'Bearer {access_token}'}, timeout=5)

    if not response.status_code == 200:
        return jsonify({'message' : 'INVALID_RESPONSE' }, status = 400)
        #요청한 response가 유효하지 않을 경우의 에러처리

    user_information = response.json() #reponse를 json형태로 변환
    kakao_id = user_information['id']
    print(f"kakao_id = {kakao_id}")

    return make_response(jsonify(kakao_id=kakao_id),200)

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
@jwt_required
def jwt_test():
    current_user_id = get_jwt_identity()
    print(current_user_id)

    return f"hello! id={current_user_id}"

if __name__ == "__main__":
    app.run(host="0.0.0.0", debug=True, port=5000)