import pymysql
from .sql import db_connector

def upload_fleaMarket(id, contact, item_image, title, content, category, price, product_name):
    db = db_connector()
    cursor = db.cursor()
    sql = """
            INSERT INTO fleaMarket (nickname, contact, item_image, title, content, category, price, product_name) 
            VALUES ((SELECT nickname FROM user WHERE id = %s),
            %s, %s, %s, %s, %s, %s, %s)
            """
    cursor.execute(sql, (id, contact, item_image, title, content, category, price, product_name))
    db.commit()
    db.close()

def get_fleaMarket():
    db = db_connector()
    cursor = db.cursor()
    sql = """
            SELECT id, nickname, item_image, title, price, time_stamp, is_sold, category
            FROM fleaMarket ORDER BY id DESC
            """
    cursor.execute(sql)
    result = cursor.fetchall()
    db.close()
    return result

def get_fleaMarket_by_id(id):
    db = db_connector()
    cursor = db.cursor()
    sql = """
            SELECT id, nickname, contact, item_image, title, content, category, price, time_stamp, is_sold
            FROM fleaMarket
            WHERE id = %s
            """
    cursor.execute(sql, id)
    result = cursor.fetchone()
    db.close()
    return result

def is_fleaMarket_owner(id):
    db = db_connector()
    cursor = db.cursor()
    sql = """
           SELECT nickname FROM user WHERE id = %s
           """
    cursor.execute(sql, id)
    result = cursor.fetchone()
    db.close()
    return result

def soldout_fleaMarket(id):
    db = db_connector()
    cursor = db.cursor()
    sql = """
            UPDATE fleaMarket SET is_sold = 1 - is_sold WHERE id = %s
            """
    cursor.execute(sql, id)
    db.commit()
    db.close()