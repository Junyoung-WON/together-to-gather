import pymysql

from module import config

def db_connector():
    db_config = config.db
    db = pymysql.connect(host=db_config['host'], port=db_config['port'], user=db_config['user'], passwd=db_config['passwd'], db=db_config['database'], charset='utf8')
    return db

def register(email, passwd):
    db = db_connector()
    cursor = db.cursor()
    sql = 'INSERT INTO user VALUES (%s, %s)'

    cursor.execute(sql, (email, passwd))
    cursor.close()
    db.commit()
    db.close()

def login(email):
    db = db_connector()
    cursor = db.cursor()
    sql = 'SELECT email, password FROM user WHERE email=%s'
    
    cursor.execute(sql, (email))
    result = cursor.fetchall()

    return result

def input_dog(dogNm,sexNm,kindNm,neuterYn,dogRegNo):
    db = db_connector()
    with db.cursor() as cursor:
        query = """
        insert into doginfo(dogNm,sexNm,kindNm,neuterYn,dogRegNo)
        values (%s, %s, %s,%s,%s)
        """
        cursor.execute(query,(dogNm,sexNm,kindNm,neuterYn,dogRegNo))
        db.commit()
        db.close()

def regi_dog(dogRegNo,dogNm,sexNm,kindNm,size,age,personality):
    db = db_connector()
    with db.cursor() as cursor:
        query = "insert into doginfo(dogRegNo,dogNm,sexNm,kindNm,size,age,personality)values (%s, %s, %s,%s,%s,%s,%s)"
        #print(query)
        cursor.execute(query,(dogRegNo,dogNm,sexNm,kindNm,size,age,personality))
        db.commit()
        db.close()