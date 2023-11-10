from flask import Blueprint, request, jsonify, make_response
from flask_jwt_extended import create_access_token, create_refresh_token, jwt_required, get_jwt_identity
from werkzeug.security import generate_password_hash, check_password_hash
import datetime, requests

from module import community_sql as sql
import base64

blue_community = Blueprint("community", __name__, url_prefix="/community")

@blue_community.route('/posting', methods=['POST'])
@jwt_required()
def posting():
    try:
        param = request.get_json()
        user_id = get_jwt_identity()
        authType = request.headers.get('authType')
        nickname = sql.get_nickname(user_id,authType)[0][0]
        title = param['title']
        content = param['content']
        #likes = 0
        print(user_id,authType,nickname,title,content)
        sql.save_post(user_id,authType,nickname,title,content)
        #return {'check':'success'}
        return make_response({'check':'success'}, 200)
    except:
        return make_response({'check':'error'}, 200)


@blue_community.route('/get_post', methods=['GET'])
@jwt_required()
def get_post():
    try:
        post_id = request.args.get('post_id')
        search = request.args.get('search')
        print(post_id)
        print(search=='')
        #user_id = get_jwt_identity()
        #authType = request.headers.get('authType')
        #nickname = sql.get_nickname(user_id,authType)[0][0]
        #print(nickname)
        result = sql.get_posts(post_id,search)
        print(result)
        columns = ['post_id','user_id','authType','nickname','title','content','timeStamp','likes']
        data_list = []
        for row in result[:-1]:
            row_data = dict(zip(columns, row))
            # datetime 객체를 문자열로 변환합니다.
            row_data['timeStamp'] = row_data['timeStamp'].strftime('%Y-%m-%d %H:%M:%S')
            data_list.append(row_data)
        return make_response(jsonify(data_list), 200)
    except:
        return make_response({'check':'error'},400)


@blue_community.route('/get_profile', methods=['GET'])
@jwt_required()
def get_profile():
    try:
        user_id = get_jwt_identity()
        authType = request.headers.get('authType')
        nickname = sql.get_nickname(user_id,authType)[0][0]
        print(nickname)
        path = sql.get_profileImage(user_id,authType)[0][0]
        print(path)
        with open(path, 'rb') as f:
            image = base64.b64encode(f.read()).decode('utf-8')
        result = {'nickname':nickname,'image':image}
        return make_response(result, 200)
    except:
        return make_response({'check':'error'},400)


@blue_community.route('/view_post', methods=['POST'])
@jwt_required()
def view_post():
    try:
        param = request.get_json()
        post_id = param['post_id']
        post = sql.view_post(post_id)[0]
        #print(post)

        row_data = list(post)[:-1]
        
        row_data[6] = row_data[6].strftime('%Y-%m-%d %H:%M:%S')
        #print(row_data)
        keys = ['post_id','user_id','authType','nickname','title','content','timeStamp','likes']
        data_dict = dict(zip(keys, row_data))
        #print(data_dict)

        comments = sql.get_comment(post_id)
        columns = ['comment_id','post_id','user_id','authType','nickname','content','timeStamp']
        data_list = []
        for row in comments:
            row_data = dict(zip(columns, row))
            # datetime 객체를 문자열로 변환합니다.
            row_data['timeStamp'] = row_data['timeStamp'].strftime('%Y-%m-%d %H:%M:%S')
            data_list.append(row_data)

        result = [data_dict,data_list] # 여기에 댓글도 넣어야 함
        print(result)
        return make_response(result, 200)
    except:
        return make_response({'check':'error'},400)


@blue_community.route('/commenting', methods=['POST'])
@jwt_required()
def commenting():
    try:
        param = request.get_json()
        user_id = get_jwt_identity()
        authType = request.headers.get('authType')
        nickname = sql.get_nickname(user_id,authType)[0][0]
        post_id = param['post_id']
        content = param['content']
        #likes = 0
        print(post_id,user_id,authType,nickname,content)
        sql.save_comment(post_id,user_id,authType,nickname,content)
        #return {'check':'success'}
        return make_response({'check':'success'}, 200)
    except:
        return make_response({'check':'error'}, 400)


@blue_community.route('/push_like', methods=['POST'])
@jwt_required()
def push_like(): 
    try:
        param = request.get_json()  # {'post_id' : ?,'type':'check' or 'push'}
        user_id = get_jwt_identity()
        authType = request.headers.get('authType')
        post_id = param['post_id']
        type = param['type']
        if(type == 'push'):
            sql.push_like(post_id,user_id,authType)
        result = sql.get_like(post_id,user_id,authType)
        return make_response(result, 200)
    except:
        return make_response({'check':'error'}, 400)



