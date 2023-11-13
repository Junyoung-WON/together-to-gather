from .sql import db_connector

def upload_calendar(id, content, image, time_stamp):
    db = db_connector()
    cursor = db.cursor()
    sql = """
            INSERT INTO calendar (nickname, content, image, time_stamp) 
            VALUES ((SELECT nickname FROM user WHERE id = %s),
            %s, %s, %s)
            """
    cursor.execute(sql, (id, content, image, time_stamp))
    db.commit()
    db.close()

def get_calendar(id):
    db = db_connector()
    cursor = db.cursor()
    sql = """
            SELECT time_stamp FROM calendar
            WHERE nickname = (SELECT nickname FROM user WHERE id = %s)
            """
    cursor.execute(sql, (id))
    result = cursor.fetchall()
    db.close()
    return result

def get_calendar_by_timestamp(time_stamp, id):
    db = db_connector()
    cursor = db.cursor()
    sql = """
            SELECT content, image FROM calendar
            WHERE DATE(time_stamp) = %s AND nickname = (SELECT nickname FROM user WHERE id = %s)
            ORDER BY id DESC
            """
    print(time_stamp, id) 
    cursor.execute(sql, (time_stamp, id))
    result = cursor.fetchone()
    db.close()
    return result