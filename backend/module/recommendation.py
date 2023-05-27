import pandas as pd
import numpy as np

from ast import literal_eval
from sklearn.feature_extraction.text import CountVectorizer
from sklearn.metrics.pairwise import cosine_similarity

from module import sql

class recommendationSystem():
    def __init__(self, keywords):
        self.data = self.setData(keywords)

    def setData(self, keywords):
        db = sql.db_connector()
        df = None
        with db.cursor() as cursor:
            query = "SELECT id, keywords, vote_average, vote_count FROM walkingTrailsInfo"
            df = pd.read_sql_query(query, db)
        new_data = {
            'id' : ['for_recommend'],
            'keywords' : keywords,
            'vote_average' : 5.0,
            'vote_count' : 5.0
        }
        new_df = pd.DataFrame(new_data)
        return pd.concat([df, new_df])
        
    def calculateSimilarity(self):
        # CountVectorizer를 적용하기 위해 공백문자로 word 단위가 구분되는 문자열로 변환.
        self.data['keywords_literal'] = self.data['keywords'].apply(lambda x : (' ').join(x.split(',')))
        # min_df는 너무 드물게로 나타나는 용어를 제거하는 데 사용. min_df = 0.01은 "문서의 1 % 미만"에 나타나는 용어를 무시한다. 
        # ngram_range는 n-그램 범위.
        count_vect = CountVectorizer(min_df=0, ngram_range=(1, 2))
        data_mat = count_vect.fit_transform(self.data['keywords_literal'])

        keyword_sim = cosine_similarity(data_mat, data_mat)

        # [:, ::-1] axis = 1 기준으로 2차원 numpy 배열 뒤집기
        self.keyword_sim_sorted_ind = keyword_sim.argsort()[:, ::-1]

        percentile = 0.6
        m = self.data['vote_count'].quantile(percentile)  # 평점을 부여하기 위한 최소 평가 수
        C = self.data['vote_average'].mean()  # 전체 영화의 평균 평점

        def weighted_vote_average(record):
            v = record['vote_count']  # 영화에 평가를 매긴 횟수
            R = record['vote_average']  # 영화의 평균 평점

            return ( (v/(v+m)) * R ) + ( (m/(m+v)) * C )  # 가중 평점 계산 식

        self.data['weighted_vote'] = self.data.apply(weighted_vote_average, axis=1)

        # print(self.data[['id', 'weighted_vote', 'vote_count']].sort_values('weighted_vote', ascending=False)[:10])

    def findSim(self):
        top_n = 3
        id_walkingTrail = self.data[self.data['id'] == 'for_recommend']
        walkingTrail_index = id_walkingTrail.index.values

        # top_n의 2배에 해당하는 장르 유사성이 높은 인덱스 추출
        similar_indexes = self.keyword_sim_sorted_ind[walkingTrail_index, :(top_n*2)]
        # reshape(-1) 1차열 배열 반환
        similar_indexes = similar_indexes.reshape(-1)
        # 기준 산책로 인덱스는 제외
        similar_indexes = similar_indexes[similar_indexes != walkingTrail_index]

        # top_n의 2배에 해당하는 후보군에서 weighted_vote가 높은 순으로 top_n만큼 추출
        return self.data.iloc[similar_indexes].sort_values('weighted_vote', ascending=False)[:top_n]   