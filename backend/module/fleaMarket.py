from flask import Blueprint, request, jsonify, make_response
from flask_jwt_extended import create_access_token, create_refresh_token, jwt_required, get_jwt_identity
from werkzeug.security import generate_password_hash, check_password_hash
import datetime, requests

from module import fleaMarket_sql as sql
import os
from datetime import datetime
import base64

blue_flea = Blueprint("fleaMarket", __name__, url_prefix="/flea")

@blue_flea.route('/get_price', methods=['POST'])
def get_price():
    param = request.get_json()
    print(param['category'])
    result = 1000 # 추후 머신러닝으로 가격 예측 코드 추가
    return make_response(jsonify(result), 200)

@blue_flea.route('/upload_flea', methods=['POST'])
@jwt_required()
def upload_flea():
    phone_number = request.form['phone_number']
    title = request.form['title']
    content = request.form['content']
    category = request.form['category']
    price = request.form['price']

    item_image = request.files['item_image']
    filename = str(get_jwt_identity()) + '_' + datetime.now().strftime('%Y%m%d%H%M%S%f') + '.png'
    path = os.path.join('./file/fleaMarket_imgs/', filename)
    item_image.save(path)

    id = get_jwt_identity()

    sql.upload_fleaMarket(id, phone_number, path, title, content, category, price)

    return make_response(jsonify(id), 200)

@blue_flea.route('/get_fleas', methods=['GET'])
def get_flea():
    results = sql.get_fleaMarket()

    fleas = []
    for result in results:
        flea = {}
        flea['id'] = result[0]
        flea['nickname'] = result[1]
        with open(result[2], 'rb') as f:
            flea['image'] = base64.b64encode(f.read()).decode('utf-8')
        flea['title'] = result[3]
        flea['price'] = result[4]
        flea['time_stamp'] = result[5].strftime('%m월%d일%H시%M분')
        flea['is_sold'] = result[6]
        fleas.append(flea)

    return make_response(jsonify({'fleas': fleas}), 200, {'Content-Type': 'application/json'})

@blue_flea.route('/get_flea_by_id', methods=['GET'])
@jwt_required()
def get_flea_by_id():
    param = request.get_param()
    id = param['id']
    # get_fleaMarket_by_id의 nickname과
    # is_fleaMarket_owner의 nickname이 같으면
    # is_owner = True
    return id