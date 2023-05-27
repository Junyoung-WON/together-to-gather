from sklearn.ensemble import RandomForestClassifier
from sklearn.preprocessing import MultiLabelBinarizer
from sklearn.model_selection import train_test_split
import joblib, os
import pandas as pd
from PIL import Image

class keyWordModel():
    def __init__(self):
        self.keywords = {(255,255,255):"도로", (249,178,156):"큰도로", (252, 214, 164):"큰도로", (247, 250, 191):"큰도로", (173, 209, 158):"숲",
                (200, 250, 204):"공원", (170, 224, 203):"운동장", (224, 223, 223):"주거지역", (170, 211, 223):"물", (217, 208, 201):"건물", (255, 255, 229):"학교"}
        self.mlb, self.x, self.y = self.getDataset()
        
    def getDataset(self):
        df = pd.read_csv('file/dataset/scikit_test.csv')

        # 키워드를 '/'로 분리
        df['keywords'] = df['keywords'].str.strip('()').str.split('/')

        # 데이터 준비
        x = df.drop('keywords', axis=1)
        y = df['keywords']

        # 레이블을 이진 형식으로 변환
        mlb = MultiLabelBinarizer()
        y = mlb.fit_transform(y)

        return mlb, x, y

    def train(self):
        # 모델 학습
        clf = RandomForestClassifier(n_estimators=100, random_state=42)
        clf.fit(self.x, self.y)

        # 모델 저장
        joblib.dump(clf, 'file/model/keyword.pkl')

    def predict(self, image_path):
        color_count = self.count_pixel_colors(image_path)
        color_ratio = self.color_ratio_measure(color_count)
        data = pd.DataFrame([color_ratio])

        # 모델 불러오기
        if not os.path.isfile('file/model/keyword.pkl'):
            self.train()
        clf = joblib.load('file/model/keyword.pkl')

        # 예측
        predicted = clf.predict(data)
        result = self.mlb.inverse_transform(predicted)
        return result

    # 각 rgb 값 세는 함수
    def count_pixel_colors(self, image_path):
        image = Image.open(image_path)
        image = image.convert('RGBA')
        image_data = image.getdata()

        color_count = {}

        for pixel in image_data:
            r, g, b, a = pixel
            if (r, g, b) not in self.keywords:
                continue
            index = self.keywords[(r, g, b)]
            if a == 255:
                if index in color_count:
                    color_count[index] += 1
                else:
                    color_count[index] = 1
        # del color_count[(242, 239, 233)]  # 공백 컬러 삭제

        return color_count

    # 비율 측정
    def color_ratio_measure(self, color_count):
        indexes = {"도로":0, "큰도로":0, "숲":0, "공원":0, "운동장":0, "주거지역":0, "물":0, "건물":0, "학교":0}

        total_pixels = sum(color_count.values())
        color_ratio = {color: count / total_pixels for color,
                    count in color_count.items()}
        for color, ratio in color_ratio.items():
            print(f"{color}: {ratio * 100:.2f}%")
            indexes[color] = round(ratio*100, 2)

        return indexes