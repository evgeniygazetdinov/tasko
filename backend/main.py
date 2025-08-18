from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Optional
import uuid

app = FastAPI(title="Taska API", description="API для управления задачами")

# Настройка CORS для работы с фронтендом
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173"],  # Адрес Vue.js приложения
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Модель данных для задачи
class Task(BaseModel):
    id: str
    title: str
    description: Optional[str] = None
    completed: bool = False

# Хранилище задач (в памяти для простоты)
tasks_db = {}

@app.get("/")
def read_root():
    return {"message": "Добро пожаловать в Taska API!"}

@app.get("/api/tasks", response_model=List[Task])
def get_tasks():
    return list(tasks_db.values())

@app.get("/api/tasks/{task_id}", response_model=Task)
def get_task(task_id: str):
    if task_id not in tasks_db:
        raise HTTPException(status_code=404, detail="Задача не найдена")
    return tasks_db[task_id]

@app.post("/api/tasks", response_model=Task)
def create_task(task: Task):
    task_id = str(uuid.uuid4())
    task.id = task_id
    tasks_db[task_id] = task
    return task

@app.put("/api/tasks/{task_id}", response_model=Task)
def update_task(task_id: str, task: Task):
    if task_id not in tasks_db:
        raise HTTPException(status_code=404, detail="Задача не найдена")
    task.id = task_id
    tasks_db[task_id] = task
    return task

@app.delete("/api/tasks/{task_id}")
def delete_task(task_id: str):
    if task_id not in tasks_db:
        raise HTTPException(status_code=404, detail="Задача не найдена")
    del tasks_db[task_id]
    return {"message": "Задача удалена"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
