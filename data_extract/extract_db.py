import os
import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

# Load environment variables
load_dotenv()

DB_USER = os.getenv("username")
DB_PASSWORD = os.getenv("password")
DB_HOST = os.getenv("host")  
DB_NAME = os.getenv("database_name")
DB_PORT = "6543"

engine= create_engine(f"postgresql+psycopg2://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}")   
try:
    with engine.connect() as connection:
        print("Database connection successful!")
        
except Exception as e:
    print(f"Database connection failed: {e}")
    
def extract_data(query,params=None):
    with engine.connect() as conn:
        return pd.read_sql(text(query), con= conn, params=params)

df_couriers= extract_data("select * from cde_capstone_project.couriers") 
df_order_items= extract_data("select * from cde_capstone_project.order_items")
df_orders= extract_data("select * from cde_capstone_project.orders")
df_payments= extract_data("select * from cde_capstone_project.payments")
df_restaurants= extract_data("select * from cde_capstone_project.restaurants")
df_users= extract_data("select * from cde_capstone_project.users")  

print(df_couriers.head())