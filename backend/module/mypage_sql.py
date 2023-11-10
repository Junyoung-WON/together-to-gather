import pymysql

from module import config

def db_connector():
    db_config = config.db
    db = pymysql.connect(host=db_config['host'], port=db_config['port'], user=db_config['user'], passwd=db_config['passwd'], db=db_config['database'], charset='utf8')
    return db

def get_dogInfo(user_id,authType):
    db = db_connector()
    with db.cursor() as cursor:
        query = "select dogRegNo from user where id=%s and authType=%s;"
        cursor.execute(query,(user_id,authType))
        result = cursor.fetchall()[0][0]
        #print(result)
        query = "select dogRegNo,dogNm,sexNm,kindNm,size,age,personality from dogInfo where dogRegNo = %s;"
        cursor.execute(query,result)
        result = cursor.fetchall()[0]
        #result
        db.commit()
        db.close()
        return result


def get_mypost(user_id,authType):
    db = db_connector()
    with db.cursor() as cursor:
        query = "select post_id from post where user_id=%s and authType=%s;"
        cursor.execute(query,(user_id,authType))
        result = cursor.fetchall()
        #print(result)
        #print(result)
        #query = "select dogNm,sexNm,kindNm,size,age,personality from dogInfo where dogRegNo = %s;"
        #cursor.execute(query,result)
        #result = cursor.fetchall()[0]
        #result
        db.commit()
        db.close()
        return result


def get_mymarket(nickname):
    db = db_connector()
    with db.cursor() as cursor:
        query = "select id from fleaMarket where nickname=%s;"
        cursor.execute(query,nickname)
        result = cursor.fetchall()
        #print(result)
        #query = "select dogNm,sexNm,kindNm,size,age,personality from dogInfo where dogRegNo = %s;"
        #cursor.execute(query,result)
        #result = cursor.fetchall()[0]
        #resul
        #print(result)
        db.commit()
        db.close()
        return result


