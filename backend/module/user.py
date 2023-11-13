from flask import Blueprint, request, jsonify, make_response
from flask_jwt_extended import create_access_token, create_refresh_token, jwt_required, get_jwt_identity
from werkzeug.security import generate_password_hash, check_password_hash
import datetime, requests

from module import sql

blue_user = Blueprint("user", __name__, url_prefix="/user")

'''
# jwt 관련
'''
access_expired_time = datetime.timedelta(hours=12) # 테스트용으로 짧게 설정
refresh_expired_time = datetime.timedelta(hours=24) # 테스트용으로 짧게 설정

def issuance_jwt(user_id): # jwt 발급 함수
    access_token = create_access_token(identity=user_id, expires_delta=access_expired_time)
    refresh_token = create_refresh_token(identity=user_id, expires_delta=refresh_expired_time)
    return access_token, refresh_token

# 액세스 토큰으로 사용자 검증
@blue_user.route('/verify', methods=['POST'])
@jwt_required()
def jwt_test():
    #print()
    current_user_id = get_jwt_identity()
    print(current_user_id)
    authType = request.headers.get('authType')
    result = sql.check_user(current_user_id,authType)
    if result == True:
        profilepath = sql.check_profile(current_user_id,authType)
        if(profilepath[0]==''):
            res = 1
        else:
            res = 2
    else:
        res = 0
    nickname = sql.get_nickname(current_user_id,authType)
    return make_response(jsonify(check=res,nickname=nickname), 200)

# 리프레시 토큰으로 액세스 토큰 재발급
@blue_user.route('/refresh', methods=['POST'])
@jwt_required(refresh=True)
def refresh(): 
    current_user = get_jwt_identity()   
    access_token = create_access_token(identity=current_user, expires_delta=access_expired_time)
    return jsonify(access_token=access_token)

'''
로그인/회원가입 관련
'''
# 카카오 로그인
@blue_user.route("/kakao_oauth", methods=['POST'])
def kakao_oauth():
    access_token = request.headers.get('Authorization')
    print(access_token)
    kakao_info_api = 'https://kapi.kakao.com/v2/user/me'
    response = requests.post(kakao_info_api, headers={'Authorization': f'Bearer {access_token}'}, timeout=5)

    if not response.status_code == 200:
        return jsonify({'message' : 'INVALID_RESPONSE' }, status = 400)
        #요청한 response가 유효하지 않을 경우의 에러처리

    user_information = response.json() #reponse를 json형태로 변환
    kakao_id = user_information['id']
    print(f"kakao_id = {kakao_id}")
    check = sql.check_user(kakao_id,'kakao')
    try:
        check = sql.check_user(kakao_id,'kakao')
        if check:
            exist = True
        else:
            exist = False
    except:
        exist = False
    
    
    ''' 확인되면 토큰 발급 전에 유저 테이블에 회원 저장 필요 '''
    
    access_token, refresh_token = issuance_jwt(kakao_id)
    
    return make_response(jsonify(access_token=access_token, refresh_token=refresh_token,exist = exist),200)

# 회원가입
@blue_user.route("/register", methods=['POST'])
def register():
    json = request.get_json()
    sql.register(json['email'], generate_password_hash(json['passwd']))
    return jsonify(success=True)

# 로그인
@blue_user.route("/login", methods=['POST'])
def login():
    json = request.get_json()
    email = json['email']
    passwd = json['passwd']

    if not email or not passwd:
        return make_response(jsonify(message='Email and password required'), 400)
    
    # 존재하지 않는 email 예외처리 필요

    result = sql.login(email)[0]
    if result and check_password_hash(result[1], passwd):
        access_token, refresh_token = issuance_jwt(result[0])
        return jsonify(access_token=access_token, refresh_token=refresh_token)
    else:
        return make_response(jsonify(message='Invalid email or password'), 401)