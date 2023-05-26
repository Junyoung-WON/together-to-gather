from flask import Blueprint, request, jsonify, make_response
from flask_jwt_extended import create_access_token, create_refresh_token, jwt_required, get_jwt_identity
from werkzeug.security import generate_password_hash, check_password_hash
from PIL import Image
from threading import Thread
import folium, io, os

from module import sql

blue_walkingTrail = Blueprint("walkingTrail", __name__, url_prefix="/walkingTrail")

# 좌표 리스트 데이터 받아온 후 이미지로 저장
# 좌표 리스트 json 예시
'''
{
    "coordinatesList" : "[[35.84, 128.76], [35.8412, 128.7612], [35.8407, 128.7591], [35.8412, 128.76]]"
}
'''
@blue_walkingTrail.route('/register', methods=['POST'])
def register():
    json = request.get_json()
    coordinatesList = json['coordinatesList']

    x_coordinates = [coord[0] for coord in coordinatesList]
    y_coordinates = [coord[1] for coord in coordinatesList]

    center = [sum(x_coordinates) / len(coordinatesList), sum(y_coordinates) / len(coordinatesList)]

    # zoom은 16, 17, 18로 지정
    min_x, max_x = min(x_coordinates), max(x_coordinates)
    min_y, max_y = min(y_coordinates), max(y_coordinates)

    zoom_range = 18 # default
    if (abs(center[0] - min_x) <= 0.002 or abs(center[0] - max_x) <= 0.002) and (abs(center[1] - min_y) <= 0.004 or abs(center[1] - max_y) <= 0.004):
        zoom_range = 18
    elif (abs(center[0] - min_x) <= 0.004 or abs(center[0] - max_x) <= 0.004) and (abs(center[1] - min_y) <= 0.008 or abs(center[1] - max_y) <= 0.008):
        zoom_range = 17
    else:
        zoom_range = 16
    

    map = folium.Map(location=center, zoom_start=zoom_range)

    t = Thread(target=save, args=(map,))
    t.start()

    return "success"

def save(map): # 지도 png 저장 및 키워드 추출
    # 지도 png 저장
    img_data = map._to_png(0)
    img = Image.open(io.BytesIO(img_data))
    path = os.path.join(os.getcwd(), "file/walkingTrails")
    count = len(os.listdir(path)) + 1
    img.save(f'{path}/{count}.png')
    sql.upload_walkingTrail(os.path.join("file/walkingTrails", f"{count}.png"))

    # 키워드 추출
    keywords = {(255,255,255):"도로", (249,178,156):"큰도로", (252, 214, 164):"큰도로", (247, 250, 191):"큰도로", (173, 209, 158):"숲",
                (200, 250, 204):"공원", (170, 224, 203):"운동장", (224, 223, 223):"주거지역", (170, 211, 223):"물", (217, 208, 201):"건물", (255, 255, 229):"학교"}
    
    '''
    1. scikit-learn으로 학습시킨 데이터로 키워드 자동 추출 시키기
    2. 키워드 업데이트하는 sql 구문 만들기
    ''' 