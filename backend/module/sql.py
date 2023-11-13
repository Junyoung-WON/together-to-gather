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
        insert into dogInfo(dogNm,sexNm,kindNm,neuterYn,dogRegNo)
        values (%s, %s, %s,%s,%s)
        """
        cursor.execute(query,(dogNm,sexNm,kindNm,neuterYn,dogRegNo))
        db.commit()
        db.close()

def regi_dog(dogRegNo,dogNm,sexNm,kindNm,size,age,personality):
    db = db_connector()
    with db.cursor() as cursor:
        query = "insert into dogInfo(dogRegNo,dogNm,sexNm,kindNm,size,age,personality)values (%s, %s, %s,%s,%s,%s,%s)"
        print(query)
        cursor.execute(query,(dogRegNo,dogNm,sexNm,kindNm,size,age,personality))
        db.commit()
        db.close()

def cert_add(tokenKey,dogRegNo,cert,timeStamp):
    db = db_connector()
    with db.cursor() as cursor:
        query = "insert into certification(tokenKey,dogRegNo,cert,timeStamp)values (%s, %s, %s,%s)"
        #print(query)
        cursor.execute(query,(tokenKey,dogRegNo,cert,timeStamp))
        db.commit()
        db.close()

def cert_check(tokenKey,dogRegNo):
    db = db_connector()
    with db.cursor() as cursor:
        query = "select * from certification where tokenKey=%s and dogRegNo=%s;"
        #print(query)
        cursor.execute(query,(tokenKey,dogRegNo))
        try:
            result = cursor.fetchall()
            #print(result)
            #print(type(result))
            if(result == ()):
                return False
                #return True
            #if(result == None):
            #    return False
        except:
            return False
        db.commit()
        db.close()
        return True

def cert_refresh(timeStamp):
    db = db_connector()
    with db.cursor() as cursor:
        query = "delete from certification where timeStamp < %s"
        #print(query)
        cursor.execute(query,(timeStamp))
        db.commit()
        db.close()

def check_user(id,authType):
    db = db_connector()
    with db.cursor() as cursor:
        query = "select * from user where id=%s and authType=%s;"
        #print(query)
        cursor.execute(query,(id,authType))
        try:
            result = cursor.fetchone()
            if result:
                return True
            else:
                return False
        except:
            return False
        db.commit()
        db.close()
        return False

def upload_profile(id,authType,profileImage):
    db = db_connector()
    with db.cursor() as cursor:
        query = "update user set profileImage = %s where id = %s and authType = %s;"
        print(query)
        cursor.execute(query,(profileImage,id,authType))
        db.commit()
        db.close()

def regi_user(id,dogRegNo,nickname,authType,profileImage):
    db = db_connector()
    try:
        with db.cursor() as cursor:
            query = "insert into user(id,dogRegNo,nickname,authType,profileImage)values (%s, %s, %s,%s,%s)"
            print(query)
            cursor.execute(query,(id,dogRegNo,nickname,authType,profileImage))
            print('success?')
    except:
        pass
    db.commit()
    db.close()

def get_nicknames():
    db = db_connector()
    with db.cursor() as cursor:
        query = "select nickname from user;"
        cursor.execute(query)
        result = cursor.fetchall()
        db.commit()
        db.close()
        return result

def check_dogInfo(dogRegNo):
    db = db_connector()
    with db.cursor() as cursor:
        query = "select * from dogInfo where dogRegNo=%s;"
        #print(query)
        cursor.execute(query,(dogRegNo))
        try:
            result = cursor.fetchone()
            if result:
                return True
            else:
                return False
        except:
            return False
        db.commit()
        db.close()
        return False

def get_nickname(id,authType):
    db = db_connector()
    with db.cursor() as cursor:
        query = "select nickname from user where id=%s and authType=%s;"
        #print(query)
        cursor.execute(query,(id,authType))
        db.commit()
        db.close()
        result = cursor.fetchone()
        return result

def get_dogName(dogRegNo):
    db = db_connector()
    with db.cursor() as cursor:
        query = "select dogNm from dogInfo where dogRegNo=%s;"
        print(query)
        cursor.execute(query,(dogRegNo))
        db.commit()
        db.close()
        result = cursor.fetchone()
        print(result)
        return result

def check_profile(id,authType):
    db = db_connector()
    with db.cursor() as cursor:
        query = "select profileImage from user where id=%s and authType=%s;"
        cursor.execute(query,(id,authType))
        result = cursor.fetchone()
        db.commit()
        db.close()
        return result
    
def upload_walkingTrail(path, user_id, coordinate_list):
    db = db_connector()
    with db.cursor() as cursor:
        query = "INSERT INTO walkingTrailsInfo (id, user_id, keywords, coordinate_list) VALUES (%s, %s, %s, %s)"
        cursor.execute(query,(path, user_id, "", coordinate_list))
        db.commit()
        db.close()

def update_walkingTrail(id, keywords):
    db = db_connector()
    with db.cursor() as cursor:
        query = "UPDATE walkingTrailsInfo SET keywords = %s WHERE id = %s"
        cursor.execute(query, (keywords, id))
        db.commit()
        db.close()

def get_walkingTrails():
    db = db_connector()
    with db.cursor() as cursor:
        query = "SELECT id, keywords, coordinate_list FROM walkingTrailsInfo"
        cursor.execute(query)
        result = cursor.fetchall()
        return result

def get_walkingTrail_list(id):
    db = db_connector()
    with db.cursor() as cursor:
        query = "SELECT coordinate_list FROM walkingTrailsInfo WHERE id = %s"
        cursor.execute(query, (id))
        try:
            return eval(cursor.fetchall()[0][0])
        except:
            return []

def update_walkingTrail_vote(id, vote):
    db = db_connector()
    with db.cursor() as cursor:
        query = "SELECT vote_average, vote_count FROM walkingTrailsInfo WHERE id = %s"
        cursor.execute(query, (id))
        result = cursor.fetchall()[0]
        vote_average = result[0]
        vote_count = result[1]
        
        vote_average = round((vote_average * vote_count + vote) / (vote_count + 1), 2)
        vote_count += 1

        query = "UPDATE walkingTrailsInfo SET vote_average = %s, vote_count = %s WHERE id = %s"
        cursor.execute(query, (vote_average, vote_count, id))
        db.commit()
        db.close()


def update_profile(id, profileImage):
    db = db_connector()
    with db.cursor() as cursor:
        query = "update user set profileImage=%s where id=%s;"
        cursor.execute(query, (profileImage, id))
        db.commit()
        db.close()