from module.keyword import keyWordModel
from module import sql

from PIL import Image
import os

def run(img_data):
    img = Image.open(img_data)
    path = os.path.join(os.getcwd(), "../file/walkingTrails")
    count = len(os.listdir(path)) + 1
    img.save(f'{path}/{count}.png')
    sql.upload_walkingTrail(os.path.join("../file/walkingTrails", f"{count}.png"))

    # 키워드 추출
    model = keyWordModel()
    keywords = model.predict(f'{path}/{count}.png')[0]
    
    # 키워드 업데이트 sql
    keywords_txt = ','.join(keywords)
    sql.update_walkingTrail(os.path.join("file/walkingTrails", f"{count}.png"), keywords_txt)

dir = os.listdir('imgs')
for img in dir:
    run(os.path.join("imgs", img))