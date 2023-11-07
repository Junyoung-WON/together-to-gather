from flask import Blueprint, request, jsonify, make_response
from flask_jwt_extended import create_access_token, create_refresh_token, jwt_required, get_jwt_identity
from werkzeug.security import generate_password_hash, check_password_hash
from PIL import Image
from threading import Thread
from scipy.spatial import distance
import pandas as pd
import numpy as np
import folium, io, os, math, requests, json, ast

from module import sql
from module import config
from module.keyword import keyWordModel
from module.recommendation import recommendationSystem

blue_walkingTrail = Blueprint("walkingTrail", __name__, url_prefix="/walkingTrail")

# 좌표 리스트 데이터 받아온 후 이미지로 저장
# 좌표 리스트 json 예시
'''
{
    "coordinatesList" : [[35.84, 128.76], [35.8412, 128.7612], [35.8407, 128.7591], [35.8412, 128.76]]
}
'''
@blue_walkingTrail.route('/register', methods=['POST'])
def register():
    # user_id = get_jwt_identity()
    user_id = 'dummy'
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

    t = Thread(target=save, args=(map, user_id, coordinatesList, ))
    t.start()

    return make_response(jsonify(msg='registering'), 200)

# 지도 png 저장 및 키워드 추출
def save(map, user_id, coordinatesList):
    # 지도 png 저장
    img_data = map._to_png(0)
    img = Image.open(io.BytesIO(img_data))
    path = os.path.join(os.getcwd(), "file/walkingTrails")
    count = len(os.listdir(path)) + 1
    img.save(f'{path}/{count}.png')
    sql.upload_walkingTrail(os.path.join("file/walkingTrails", f"{count}.png"), user_id, str(coordinatesList))

    # 키워드 추출
    model = keyWordModel()
    keywords = model.predict(f'{path}/{count}.png')[0]
    
    # 키워드 업데이트 sql
    keywords_txt = ','.join(keywords)
    sql.update_walkingTrail(os.path.join("file/walkingTrails", f"{count}.png"), keywords_txt)

# 산책로 추천
'''
키워드 별 대표 값 설정

1. 좌표 리스트 평균 - 현재 gps 좌표 거리 측정해서 가까운 순
2. 키워드 없는 경우 -> 가중치 기준점으로 룰렛 휠 알고리즘
'''
@blue_walkingTrail.route('/recommend', methods=['POST'])
def recommendation():
    json = request.get_json()
    keywords = json['keywords']

    if keywords == []:
        print("nonekeywords activated")
        latitude = json['latitude']
        longitude = json['longitude']
        results = nonekeywords(latitude, longitude)
    else:
        print("recommend activated")
        recommend = recommendationSystem(','.join(keywords))
        recommend.calculateSimilarity()
        results = recommend.findSim()
    
    recommended = []
    for i in range(3):
        result = []
        print(f"results = {results}")
        id = results.iloc[i]['id'].split('/')[2].split('.')[0]
        result.append(int(id))
        result.append(results.iloc[i]['keywords'])
        recommended.append(result)
    
    return make_response(jsonify(recommended = recommended), 200)

# 키워드 없는 경우 산책로 추천
def nonekeywords(x, y):
    df = pd.DataFrame(sql.get_walkingTrails(), columns=['id', 'keywords', 'coordinate_list'])

    def calculate_average_x(row):
        coordinate_list = ast.literal_eval(row[2])
        x_coords = [coord[0] for coord in coordinate_list]
        return np.mean(x_coords)

    def calculate_average_y(row):
        coordinate_list = ast.literal_eval(row[2])
        y_coords = [coord[1] for coord in coordinate_list]
        return np.mean(y_coords)
    
    df['average_x'] = df.apply(calculate_average_x, axis=1)
    df['average_y'] = df.apply(calculate_average_y, axis=1)

    def find_closest_ids(df, x, y, num_closest=3):
        # Calculate Euclidean distance to the given point for each row
        df['distance'] = df.apply(lambda row: distance.euclidean([x, y], [row['average_x'], row['average_y']]), axis=1)
        
        # Sort by distance and return the ids of the closest points
        closest_ids = df.nsmallest(num_closest, 'distance')[['id', 'keywords']]

        return closest_ids
    
    return find_closest_ids(df, x, y)

# 산책로 조회
@blue_walkingTrail.route('/view', methods=['GET'])
def view():
    trailId = request.args.get('trailId')
    latitude = float(request.args.get('latitude')) # 위도
    longitude = float(request.args.get('longitude')) # 경도

    coordinateList = sql.get_walkingTrail_list(os.path.join("file/walkingTrails", f"{trailId}.png"))
    near_idx = findNearestCoordinate(latitude, longitude, coordinateList)
    near_lat = coordinateList[near_idx][0]
    near_long = coordinateList[near_idx][1]

    # 가장 가까운  산책로 -> 유저 -> 산책로 좌표 리스트
    user2trail = get_directions(latitude, longitude, near_lat, near_long) 

    coordinateList[near_idx:near_idx] = user2trail

    return make_response(jsonify(coordinateList = coordinateList), 200)

# 하버사인 공식 (지구를 구로 가정하고 두 좌표 간의 거리를 계산)
def haversine(lat1, lon1, lat2, lon2):
    R = 6371  # Radius of the Earth in kilometers
    phi_1 = math.radians(lat1)
    phi_2 = math.radians(lat2)
    delta_phi = math.radians(lat2 - lat1)
    delta_lambda = math.radians(lon2 - lon1)
    a = math.sin(delta_phi / 2)**2 + math.cos(phi_1) * math.cos(phi_2) * math.sin(delta_lambda / 2)**2
    res = R * (2 * math.atan2(math.sqrt(a), math.sqrt(1 - a)))
    return res * 1000  # return in meters

# 현재 위치에서 가장 가까운 산책로 좌표의 인덱스 찾기
def findNearestCoordinate(latitude, longitude, coordinateList):
    nearest_index = None
    nearest_distance = None

    for i, coordinate in enumerate(coordinateList):
        distance = haversine(latitude, longitude, coordinate[0], coordinate[1])
        if nearest_distance is None or distance < nearest_distance:
            nearest_index = i
            nearest_distance = distance

    return nearest_index

# 최단 경로 조회
def get_directions(latitude, longitude, near_lat, near_long):
    appKey = config.sk_api
    headers = {"appKey": appKey}
    params = {
        "startX": near_long,
        "startY": near_lat,
        "endX": longitude,
        "endY": latitude,
        "reqCoordType": "WGS84GEO",
        "resCoordType": "WGS84GEO",
        "startName": "start",
        "endName": "end",
        "searchOption": 10
    }

    response = requests.post("https://apis.openapi.sk.com/tmap/routes/pedestrian", headers=headers, params=params)

    directions = []
    if response.status_code == 200:
        directions = json.loads(response.text)
    
    coordinates = []
    for feature in directions['features']:
        geometry = feature['geometry']
        if geometry['type'] == 'LineString':
            # [경도, 위도] -> [위도, 경도]로 변환
            line_coordinates = [[coord[1], coord[0]] for coord in geometry['coordinates']]
            coordinates.extend(line_coordinates)
    
    reversed_coordinates = coordinates[::-1]
    return coordinates + reversed_coordinates

# 산책로 평점
@blue_walkingTrail.route('/eval', methods=['POST'])
def eval():
    json = request.get_json()
    trailId = json['trailId']
    vote = json['vote']

    id = os.path.join("file/walkingTrails", f"{trailId}.png")

    sql.update_walkingTrail_vote(id, vote)

    return make_response(jsonify(msg = "voted"), 200)
