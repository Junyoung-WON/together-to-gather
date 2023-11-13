from flask import Blueprint, request, jsonify, make_response
from flask_jwt_extended import create_access_token, create_refresh_token, jwt_required, get_jwt_identity
from werkzeug.security import generate_password_hash, check_password_hash
import datetime, requests

from module import mypage_sql
from module import community_sql
import base64

blue_mypage = Blueprint("mypage", __name__, url_prefix="/mypage")

@blue_mypage.route('/get_mypage', methods=['GET'])
@jwt_required()
def get_mypage():
    try:
        user_id = get_jwt_identity()
        authType = request.headers.get('authType')
        nickname = community_sql.get_nickname(user_id,authType)[0][0]
        #print(nickname)
        path = community_sql.get_profileImage(user_id,authType)[0][0]
        #print(path)
        with open(path, 'rb') as f:
            image = base64.b64encode(f.read()).decode('utf-8')
        doginfo = mypage_sql.get_dogInfo(user_id,authType)
        doginfo = list(doginfo)
        print(doginfo)
        keys = ['dogRegNo','dogNm','sexNm','kindNm','size','age','personality']
        doginfo = dict(zip(keys, doginfo))
        tmps = list(mypage_sql.get_mypost(user_id,authType))
        posts = []
        for i in tmps:
            posts.append(i[0])
        print(posts)
        tmps = list(mypage_sql.get_mymarket(nickname))
        markets=[]
        for i in tmps:
            markets.append(i[0])
        print(markets)
        result = [{'nickname':nickname,'image':image},doginfo,{'posts':posts},{'markets':markets}]
        #result = {'check':'success'}
        return make_response(result, 200)
    except:
        return make_response({'check':'error'},400)
