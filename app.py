from flask import Flask, jsonify, make_response
from flask_jwt_extended import JWTManager

from module import config
from module import user

app = Flask(__name__)
app.config['JWT_SECRET_KEY'] = config.jwt_key
jwt = JWTManager(app)

# 만료 체크
@jwt.expired_token_loader
def expired_token_callback(jwt_header, jwt_payload):
    if jwt_payload['type'] == 'refresh': # 리프레시 토큰 만료일 경우 재로그인 필요
        return make_response(jsonify(message='The refresh token has expired. Please log in again.', token='refresh'), 401)
    else: # 액세스 토큰 만료일 경우 refresh 토큰 값을 헤더에 넣고 /user/refresh로 요청
        return make_response(jsonify(message='The access token has expired. Please request a new one.', token='access'), 401)

def register_blueprints():
    app.register_blueprint(user.blue_user)

if __name__ == "__main__":
    register_blueprints()
    app.run(host="0.0.0.0", debug=True, port=5000)
    