from flask import Blueprint, request, jsonify, make_response
from flask_jwt_extended import create_access_token, create_refresh_token, jwt_required, get_jwt_identity
from werkzeug.security import generate_password_hash, check_password_hash
import datetime

from module import calendar_sql as sql
import os
from datetime import datetime
import base64

blue_calendar = Blueprint("calendar", __name__, url_prefix="/calendar")

@blue_calendar.route('/upload', methods=['POST'])
@jwt_required()
def upload_calendar():
    id = get_jwt_identity()
    print(id)
    content = request.form['content']
    time_stamp = request.form['time_stamp']
    print(f"timestamp = {time_stamp}")

    image = request.files['image']
    filename = str(get_jwt_identity()) + '_' + datetime.now().strftime('%Y%m%d%H%M%S%f') + '.png'
    path = os.path.join('./file/calendar_imgs/', filename)
    image.save(path)
    print(path)

    sql.upload_calendar(id, content, path, time_stamp)

    return make_response(jsonify({"message":"upload success"}), 200)

@blue_calendar.route('/get', methods=['GET'])
@jwt_required()
def get_calendar():
    id = get_jwt_identity()
    result = sql.get_calendar(id)
    
    # 날짜 형식 변경
    formatted_result = []
    for date in result:
        # yyyy-dd-mm 형식으로 포맷
        formatted_date = date[0].strftime('%Y-%m-%d')
        formatted_result.append([formatted_date])

    return make_response(jsonify({"dates":formatted_result}), 200)

@blue_calendar.route('/get_by_timestamp', methods=['GET'])
@jwt_required()
def get_calendar_by_timestamp():
    id = get_jwt_identity()
    print(id)
    time_stamp = request.args.get('time_stamp')
    result = sql.get_calendar_by_timestamp(time_stamp, id)
    
    calendar = {}
    calendar['content'] = result[0]
    with open(result[1], 'rb') as f:
        calendar['image'] = base64.b64encode(f.read()).decode('utf-8')
    
    return make_response(jsonify(calendar), 200)