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
    title = request.form['title']
    product_name = request.form['product_name']
    category = request.form['category']
    content = request.form['content']

    print(category)
    result = 1000 # 추후 머신러닝으로 가격 예측 코드 추가
    return make_response(jsonify({"price":result}), 200)

@blue_flea.route('/upload_flea', methods=['POST'])
@jwt_required()
def upload_flea():
    contact = request.form['contact']
    title = request.form['title']
    content = request.form['content']
    category = request.form['category']
    price = request.form['price']
    product_name = request.form['product_name']

    item_image = request.files['item_image']
    filename = str(get_jwt_identity()) + '_' + datetime.now().strftime('%Y%m%d%H%M%S%f') + '.png'
    path = os.path.join('./file/fleaMarket_imgs/', filename)
    item_image.save(path)

    id = get_jwt_identity()

    sql.upload_fleaMarket(id, contact, path, title, content, category, price, product_name)

    return make_response(jsonify({"message":"upload success"}), 200)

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
        flea['category'] = result[7]
        fleas.append(flea)

    return make_response(jsonify({'fleas': fleas}), 200, {'Content-Type': 'application/json'})

@blue_flea.route('/get_flea_by_id', methods=['GET'])
@jwt_required()
def get_flea_by_id():
    id = request.args.get('id')
    result1 = sql.get_fleaMarket_by_id(id)
    nickname1 = result1[1]
    result2 = sql.is_fleaMarket_owner(get_jwt_identity())
    nickname2 = result2[0]
    
    result = {}
    result['id'] = result1[0]
    result['nickname'] = result1[1]
    result['contact'] = result1[2]
    with open(result1[3], 'rb') as f:
        result['image'] = base64.b64encode(f.read()).decode('utf-8')
    result['title'] = result1[4]
    result['content'] = result1[5]
    result['category'] = result1[6]
    result['price'] = result1[7]
    result['time_stamp'] = result1[8].strftime('%m월%d일%H시%M분')
    result['is_sold'] = result1[9]

    if nickname1 == nickname2:
        result['is_owner'] = True
    else:
        result['is_owner'] = False

    return make_response(jsonify(result), 200, {'Content-Type': 'application/json'})

@blue_flea.route('/soldout_flea', methods=['POST'])
def soldout_flea():
    id = request.form['id']
    sql.soldout_fleaMarket(id)
    return make_response(jsonify({"message":"update success"}), 200)