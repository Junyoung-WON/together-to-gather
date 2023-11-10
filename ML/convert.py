import pandas as pd

df = pd.read_csv('crawling.csv')
# 하네스, 목줄 - 산책
# 영양제 - 건강/관리
# 애견가위, 강아지샴푸, 애견칫솔 - 미용/목욕
# 배변패드 - 배변
# 강아지장난감 - 장난감
# 강아지용품, 애견용품 - 기타

df.loc[df['category'] == '하네스', 'category'] = '산책'
df.loc[df['category'] == '목줄', 'category'] = '산책'
df.loc[df['category'] == '영양제', 'category'] = '건강/관리'
df.loc[df['category'] == '애견가위', 'category'] = '미용/목욕'
df.loc[df['category'] == '강아지샴푸', 'category'] = '미용/목욕'
df.loc[df['category'] == '애견칫솔', 'category'] = '미용/목욕'
df.loc[df['category'] == '배변패드', 'category'] = '배변'
df.loc[df['category'] == '강아지장난감', 'category'] = '장난감'
df.loc[df['category'] == '강아지용품', 'category'] = '기타'
df.loc[df['category'] == '애견용품', 'category'] = '기타'

df = df[df['price'] != '나눔🧡']

print(df)
df.to_csv('converted_crawling.csv', index=False)
