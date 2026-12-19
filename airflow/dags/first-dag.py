from airflow.sdk import DAG
from pendulum import DateTime   
from airflow.providers.standard.operators.bash import BashOperator
from airflow.providers.standard.operators.python import PythonOperator

with DAG(
    dag_id="first-dag",
    start_date=DateTime(2026, 10, 21),
    schedule=None
):
    first_task = BashOperator(
        task_id="first-task",
        bash_command="echo 'This is our first Airflow task!'"
    )
    
    def message():
        print("This is our second Airflow task!")
        
    
    second_task = PythonOperator(
        task_id="second-task",
        python_callable=message
    )
    
    first_task >> second_task
    
    