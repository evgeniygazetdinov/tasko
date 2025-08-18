<template>
  <div class="container">
    <h1>Taska - Управление задачами</h1>
    
    <div class="add-task">
      <h2>Добавить задачу</h2>
      <input v-model="newTask.title" placeholder="Название задачи" />
      <textarea v-model="newTask.description" placeholder="Описание задачи"></textarea>
      <button @click="addTask">Добавить</button>
    </div>
    
    <div class="tasks">
      <h2>Список задач</h2>
      <div v-if="tasks.length === 0" class="no-tasks">Нет задач</div>
      <div v-for="task in tasks" :key="task.id" class="task" :class="{ completed: task.completed }">
        <div class="task-header">
          <h3>{{ task.title }}</h3>
          <div class="task-actions">
            <input type="checkbox" v-model="task.completed" @change="updateTask(task)" />
            <button @click="deleteTask(task.id)" class="delete">Удалить</button>
          </div>
        </div>
        <p>{{ task.description }}</p>
      </div>
    </div>
  </div>
</template>

<script>
import axios from 'axios';

export default {
  data() {
    return {
      tasks: [],
      newTask: {
        title: '',
        description: '',
        completed: false
      }
    }
  },
  mounted() {
    this.fetchTasks();
  },
  methods: {
    async fetchTasks() {
      try {
        const response = await axios.get('http://localhost:8000/api/tasks');
        this.tasks = response.data;
      } catch (error) {
        console.error('Ошибка при получении задач:', error);
      }
    },
    async addTask() {
      if (!this.newTask.title) return;
      
      try {
        await axios.post('http://localhost:8000/api/tasks', {
          id: '',  // ID будет сгенерирован на сервере
          title: this.newTask.title,
          description: this.newTask.description,
          completed: false
        });
        
        // Очистить форму и обновить список задач
        this.newTask.title = '';
        this.newTask.description = '';
        this.fetchTasks();
      } catch (error) {
        console.error('Ошибка при добавлении задачи:', error);
      }
    },
    async updateTask(task) {
      try {
        await axios.put(`http://localhost:8000/api/tasks/${task.id}`, task);
      } catch (error) {
        console.error('Ошибка при обновлении задачи:', error);
      }
    },
    async deleteTask(taskId) {
      try {
        await axios.delete(`http://localhost:8000/api/tasks/${taskId}`);
        this.fetchTasks();
      } catch (error) {
        console.error('Ошибка при удалении задачи:', error);
      }
    }
  }
}
</script>

<style>
.container {
  max-width: 800px;
  margin: 0 auto;
  padding: 20px;
  font-family: Arial, sans-serif;
}

h1 {
  text-align: center;
  color: #333;
}

.add-task {
  background: #f5f5f5;
  padding: 20px;
  border-radius: 5px;
  margin-bottom: 20px;
}

.add-task input, .add-task textarea {
  width: 100%;
  padding: 10px;
  margin-bottom: 10px;
  border: 1px solid #ddd;
  border-radius: 4px;
}

.add-task textarea {
  height: 100px;
}

button {
  background: #4CAF50;
  color: white;
  border: none;
  padding: 10px 15px;
  border-radius: 4px;
  cursor: pointer;
}

button:hover {
  background: #45a049;
}

.task {
  background: #fff;
  padding: 15px;
  border-radius: 5px;
  margin-bottom: 10px;
  box-shadow: 0 2px 4px rgba(0,0,0,0.1);
}

.task.completed {
  background: #e8f5e9;
}

.task-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.task-actions {
  display: flex;
  align-items: center;
}

.task-actions input {
  margin-right: 10px;
}

.delete {
  background: #f44336;
}

.delete:hover {
  background: #d32f2f;
}

.no-tasks {
  text-align: center;
  color: #999;
  padding: 20px;
}
</style>
