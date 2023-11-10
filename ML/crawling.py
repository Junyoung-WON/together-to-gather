import requests
from bs4 import BeautifulSoup
import pandas as pd

# 입력 매물 검색
def Search(search_word):
    # 크롤링 결과 저장 변수
    data = {'title': [],
            # 'product_name':[],
            'category':[],
            'price': [],
            'content': []
    }

    search_word = search_word.split(" ")
    url = 'https://www.daangn.com/search/{}%20{}'.format(search_word[0], search_word[1])

    # 봇으로 접근 시 차단될 수도 있어 유저 정보를 같이 보내기 위함함
    headers = {
        'user-agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/79.0.3945.130 Safari/537.36'}

    r = requests.get(url, headers=headers)

    soup = BeautifulSoup(r.text, 'html.parser')

    contents = soup.find_all('article', class_ = 'flea-market-article flat-card')

    for i in contents:
        title = i.find('span') # 제목
        price = i.find('p', class_ = 'article-price')         # 가격
        link = 'https://www.daangn.com' + i.find('a')['href'] # 링크

        data['title'].append(title.text.strip())
        data['price'].append(price.text.strip().replace('원', '').replace(',',''))
        data['category'].append(search_word[1])

        # 링크 접속
        r = requests.get(link, headers=headers)
        soup = BeautifulSoup(r.text, 'html.parser')
        content = soup.find('div', id='article-detail')
        
        data['content'].append(content.text.strip().replace('\n', ' '))

    new_df = pd.DataFrame(data)
    print(new_df)

    exist_df = pd.read_csv('crawling.csv')    
    combined_data = pd.concat([exist_df, new_df], ignore_index=True)

    # Save combined data to CSV
    combined_data.to_csv('crawling.csv', index=False)

if __name__ == '__main__':
    region = ['경산', '대구', '서울', '부산', '광주', '대전', '울산', '인천', '세종', '경기', '강원', '충북', '충남', '전북', '전남', '경북', '경남', '제주']
    category = ['사료', '간식', '영양제', '하네스', '목줄', '애견가위', '강아지샴푸', '애견칫솔', '배변패드', '강아지장난감', '강아지용품', '애견용품']
    # 하네스, 목줄 - 산책
    # 영양제 - 건강/관리
    # 애견가위, 강아지샴푸, 애견칫솔 - 미용/목욕
    # 배변패드 - 배변
    # 강아지장난감 - 장난감
    # 강아지용품, 애견용품 - 기타

    # print(len(region)*len(category)*6)

    for i in region:
        for j in category:
            Search(i + ' ' + j)