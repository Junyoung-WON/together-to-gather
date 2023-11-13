import pymysql

from module import config

def db_connector():
    db_config = config.db
    db = pymysql.connect(host=db_config['host'], port=db_config['port'], user=db_config['user'], passwd=db_config['passwd'], db=db_config['database'], charset='utf8')
    return db

def get_nickname(user_id,authType):
    db = db_connector()
    with db.cursor() as cursor:
        query = "select nickname from user where id = %s and authType = %s;"
        cursor.execute(query,(user_id,authType))
        result = cursor.fetchall()
        db.commit()
        db.close()
        return result

def save_post(user_id,authType,nickname,title,content):
    db = db_connector()
    with db.cursor() as cursor:
        likes = 0
        likes_id = ""
        query = "insert into post(user_id,authType,nickname,title,content,likes,likes_id)values (%s, %s, %s,%s,%s,%s,%s)"
        cursor.execute(query,(user_id,authType,nickname,title,content,likes,likes_id))
        #result = cursor.fetchall()
        db.commit()
        db.close()

def get_posts(post_id,search):
    db = db_connector()
    with db.cursor() as cursor:
        if(post_id=='0'):
            query = "SELECT max(post_id) from post"
            cursor.execute(query)
            result = cursor.fetchall()[0][0]
            post_id=str(result+1)
        if(search==''):
            #query = "SELECT * FROM post WHERE post_id > %s ORDER BY post_id ASC LIMIT 20;"
            query = "SELECT * FROM post WHERE post_id < %s ORDER BY post_id DESC LIMIT 20;"
            cursor.execute(query,post_id)
        else:
            #query = "SELECT * FROM post WHERE post_id > %s and (title like %s or content like %s) ORDER BY post_id ASC LIMIT 20;"
            query = "SELECT * FROM post WHERE post_id < %s and (title like %s or content like %s) ORDER BY post_id DESC LIMIT 20;"
            cursor.execute(query,(post_id,search,search))
        result = cursor.fetchall()
        db.commit()
        db.close()
        return result

def get_profileImage(user_id,authType):
    db = db_connector()
    with db.cursor() as cursor:
        query = "select profileImage from user where id = %s and authType = %s;"
        cursor.execute(query,(user_id,authType))
        result = cursor.fetchall()
        db.commit()
        db.close()
        return result

def view_post(post_id):
    db = db_connector()
    with db.cursor() as cursor:
        query = "select * from post where post_id = %s;"
        cursor.execute(query,post_id)
        result = cursor.fetchall()
        db.commit()
        db.close()
        return result


def save_comment(post_id,user_id,authType,nickname,content):
    db = db_connector()
    with db.cursor() as cursor:
        #likes = 0
        query = "insert into comment(post_id,user_id,authType,nickname,content)values (%s, %s, %s,%s,%s)"
        cursor.execute(query,(post_id,user_id,authType,nickname,content))
        #result = cursor.fetchall()
        db.commit()
        db.close()


def get_comment(post_id):
    db = db_connector()
    with db.cursor() as cursor:
        #likes = 0
        query = "select * from comment where post_id = %s;"
        cursor.execute(query,post_id)
        result = cursor.fetchall()
        db.commit()
        db.close()
        return result

def push_like(post_id,user_id,authType):
    user_id = str(user_id)
    db = db_connector()
    with db.cursor() as cursor:
        #likes = 0
        query = "select likes_id from post where post_id=%s;"
        cursor.execute(query,post_id)
        result = cursor.fetchall()[0][0]
        if((authType+'_'+user_id) in result):
            result = result.replace((authType+'_'+user_id),'')
            #print(result == (authType+'_'+user_id))
            query = "update post set likes_id=%s where post_id = %s"
            cursor.execute(query,(result,post_id))
            db.commit()
            query = "update post set likes=likes-1 where post_id = %s"
            cursor.execute(query,post_id)
            db.commit()
            db.close()
            return False
            # 좋아요 빼기
        else:
            result = result+(authType+'_'+user_id)
            query = "update post set likes_id=%s where post_id = %s"
            cursor.execute(query,(result,post_id))
            db.commit()
            query = "update post set likes=likes+1 where post_id = %s"
            cursor.execute(query,post_id)
            db.commit()
            db.close()
            return True
            #좋아요 넣기


def get_like(post_id,user_id,authType):
    user_id = str(user_id)
    db = db_connector()
    with db.cursor() as cursor:
        query = "select likes_id from post where post_id = %s;"
        cursor.execute(query,post_id)
        result = cursor.fetchall()[0][0]
        if((authType+'_'+user_id) in result):
            islike = True
        else:
            islike = False
        query = "select likes from post where post_id = %s;"
        cursor.execute(query,post_id)
        result = cursor.fetchall()[0][0]
        print(result)
        db.commit()
        db.close()
        return {'islike':islike,'likes':result}
