from flask import Flask, jsonify, make_response,request
from flask_jwt_extended import JWTManager,get_jwt_identity,jwt_required

from module import config
from module import user
from module import sql
from module import walkingTrail

import pymysql
import time
import requests
import pprint
import json
import os
import re

app = Flask(__name__)
app.config['JWT_SECRET_KEY'] = config.jwt_key
jwt = JWTManager(app)

small = {'포메라니안','푸들','요크셔테리어','치와와','닥스훈트','페키니즈','패키니즈','시추','시츄','말티즈',
         '미니핀','화이트 테리어','퍼그','비숑','비숑 프리제','그레이 하운드','빠삐용'}
middle = {'시바이누','시바','시바견','미니어쳐 슈나우져','미니어처 슈나우져','미니어쳐 슈나우저','미니어처 슈나우저',
          '스피츠','재패니즈 스피츠','제패니즈 스피츠','불독','불도그','웰시코기',
          '보더콜리','코커스파니엘','비글'}
big = {'말라뮤트','도베르만','롯트와일러','러프콜리','샤모예드','사모예드','셰퍼트','셰퍼드','허스키','골든리트리버',
       '시베리안 허스키','마리노이즈','차우차우','달마시안','진돗개','삽살개','스탠다드 푸들','라이카',
       '샤페이','풍산개','세인트 버나드'}
    
@app.route('/dogcheck',methods=['POST']) # {"dog_reg_no":"410100008231638","owner_nm":"임소현"}
@jwt_required()
def dogcheck():
    param = request.get_json()
    url = "http://apis.data.go.kr/1543061/animalInfoSrvc/animalInfo?dog_reg_no="+ param['dog_reg_no'] +"&owner_nm="+ param['owner_nm'] +"&_type=json&serviceKey=xhquaZ6vsEzaGfO2%2Bg2mHZ%2BS1Rsitt%2FSsm3dNQCdnndfgGnNN%2B9wAbbF1ZirNZ9Bc2evAl7cwVYGDIFbOHOZfA%3D%3D"
    try:
        timeStamp = int(time.time())-5000
        sql.cert_refresh(timeStamp)
        response = requests.get(url,timeout = 5)
        contents = response.text
        json_ob = json.loads(contents)
        body = json_ob['response']['body']
        if(body =={}):
            res = {
                'check':'fail',
                'reason':'unregistered'
                }
            return res
        if(json_ob['response']['body']['item']['aprGbNm']=='미승인'):
            res = {
                'check':'fail',
                'reason':'unapproved'
                }
            return res
        dogNm = json_ob['response']['body']['item']['dogNm']
        sexNm = json_ob['response']['body']['item']['sexNm']
        kindNm = json_ob['response']['body']['item']['kindNm']
        #kindNm = '푸들'
        neuterYn = json_ob['response']['body']['item']['neuterYn']
        dogRegNo = json_ob['response']['body']['item']['dogRegNo']
        
        #sql.input_dog(dogNm,sexNm,kindNm,neuterYn,dogRegNo)
        
        res = {'check':'ok'}
        res['dogRegNo']=dogRegNo
        res['dogNm']=dogNm
        res['sexNm']=sexNm
        res['kindNm']=kindNm
        if(kindNm in small):
            res['size']='small'
        elif(kindNm in middle):
            res['size']='middle'
        elif(kindNm in big):
            res['size']='big'
        else:
            res['size']='unknown'
        #res['neuterYn']=neuterYn
        tokenKey = request.headers.get('Authorization')
        timeStamp = int(time.time())
        if(sql.cert_check(tokenKey,dogRegNo)==True):
            return {'check':'certificated'}
        if(sql.check_dogInfo(dogRegNo)==True):
            return {'check':'existed dog'}
        sql.cert_add(tokenKey,dogRegNo,True,timeStamp)

        return res
    except:
        return {'check':'error'}

@app.route('/dogreg',methods=['POST'])
@jwt_required()
def dogreg():
    param = request.get_json()
    #dogRegNo,dogNm,sexNm,kindNm,size,age,personality
    try:
        timeStamp = int(time.time())-5000
        sql.cert_refresh(timeStamp)
        dogRegNo = param['dogRegNo']
        print(dogRegNo)
        dogNm = param['dogNm']
        print(dogNm)
        sexNm = param['sexNm']
        print(sexNm)
        kindNm = param['kindNm']
        print(kindNm)
        size = param['size']
        print(size)
        age = int(param['age'])
        print(age)
        personality = param['personality']
        print(personality)
        tokenKey = request.headers.get('Authorization')
        if(sql.cert_check(tokenKey,dogRegNo)==False):
            return {'check':'not certification'}
        if(sql.check_dogInfo(dogRegNo)==True):
            return {'check':'existed dog'}
        sql.regi_dog(dogRegNo,dogNm,sexNm,kindNm,size,age,personality)
        id = get_jwt_identity()
        #
        exist_nick = sql.get_nickname()
        nicklist=[]
        existlist=[]
        r = re.compile('^('+dogNm+')\d{4}$')
        for i in exist_nick:
            if(r.match(i[0])!=None):
                nicklist.append(i[0])
        if(nicklist==[]):
            nickname = dogNm+'0001'
        else:
            nicklist.sort(reverse=True)
            number = str(int(nicklist[0][-4:])+1).zfill(4)
            nickname = dogNm+number
        # 
        authType = request.headers.get('authType')
        profileImage = ''
        sql.regi_user(id,dogRegNo,nickname,authType,profileImage)
        # 존재유무 체크 (인증때 하는것이 나을지도)
        return {'check' : 'success'}
    except:
        return {'check':'error'}

@app.route('/profileSet',methods=['POST']) # 로그인 타입(authType) 전달해야 함 ex) kakao,naver
@jwt_required()
def profileSet():
    param = request.get_json()
    try:
        f = request.files['file']
        user_id = request.headers.get('authType') +'_'+ get_jwt_identity()
        path = './file/profile/'+user_id+'.png'
        f.save(path)

        ''' object detection 으로 강아지 얼굴인지 판별해서 T/F 넘기기 = dog_check '''
        #임시
        dog_check = True
        #

        if dog_check:
            sql.upload_profile(get_jwt_identity(),param['authType'],path)
            return {'check' : 'success'}
        else:
            if os.path.isfile(path):
                os.remove(path)
            return {'check' : 'fail'}

    except:
        return {'check':'error'}

@app.route('/nicktest',methods=['POST'])
def nicktest():
    param = request.get_json()
    dogNm = param['dogNm']
    exist_nick = sql.get_nickname()
    nicklist=[]
    existlist=[]
    r = re.compile('^('+dogNm+')\d{4}$')
    for i in exist_nick:
        if(r.match(i[0])!=None):
            nicklist.append(i[0])
    if(nicklist==[]):
        nickname = dogNm+'0001'
    else:
        nicklist.sort(reverse=True)
        number = str(int(nicklist[0][-4:])+1).zfill(4)
        nickname = dogNm+number
    return make_response(jsonify(nickname=nickname), 200)

@jwt.expired_token_loader
def expired_token_callback(jwt_header, jwt_payload):
    if jwt_payload['type'] == 'refresh': # 리프레시 토큰 만료일 경우 재로그인 필요
        return make_response(jsonify(msg='The refresh token has expired. Please log in again.'), 401)
    else: # 액세스 토큰 만료일 경우 refresh 토큰 값을 헤더에 넣고 /user/refresh로 요청
        return make_response(jsonify(msg='The access token has expired. Please request a new one.'), 401)

def register_blueprints():
    app.register_blueprint(user.blue_user)
    app.register_blueprint(walkingTrail.blue_walkingTrail)


if __name__ == "__main__":
    register_blueprints()
    app.run(host="0.0.0.0", debug=True, port=5000)
    