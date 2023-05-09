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