<script setup>
import dayjs from 'dayjs'
import { computed, onMounted, ref } from 'vue'
import { request } from './api/client'

const items = ref([])
const loading = ref(false)
const errorMessage = ref('')
const form = ref({
  name: '',
  description: '',
  price: 0,
})
const editingId = ref(null)

const formTitle = computed(() => (editingId.value ? '编辑 Item' : '新增 Item'))
const isEditing = computed(() => editingId.value !== null)

const resetForm = () => {
  form.value = { name: '', description: '', price: 0 }
  editingId.value = null
}

const formatTime = (value) => {
  if (!value) {
    return '-'
  }
  const formatted = dayjs(value).format('YYYY-MM-DD HH:mm:ss')
  return formatted === 'Invalid Date' ? value : formatted
}

const loadItems = async () => {
  loading.value = true
  errorMessage.value = ''
  try {
    items.value = await request('/items')
  } catch (error) {
    errorMessage.value = error.message
  } finally {
    loading.value = false
  }
}

const saveItem = async () => {
  if (!form.value.name.trim()) {
    errorMessage.value = '名称不能为空'
    return
  }

  errorMessage.value = ''
  const payload = {
    name: form.value.name.trim(),
    description: form.value.description.trim(),
    price: Number(form.value.price) || 0,
  }

  try {
    if (editingId.value !== null) {
      await request(`/items/${editingId.value}`, {
        method: 'PUT',
        data: payload,
      })
    } else {
      await request('/items', {
        method: 'POST',
        data: payload,
      })
    }
    resetForm()
    await loadItems()
  } catch (error) {
    errorMessage.value = error.message
  }
}

const startEdit = (item) => {
  editingId.value = item.id
  form.value = {
    name: item.name,
    description: item.description,
    price: item.price ?? 0,
  }
}

const removeItem = async (item) => {
  if (!window.confirm(`确定删除 "${item.name}" 吗？`)) {
    return
  }

  errorMessage.value = ''
  try {
    await request(`/items/${item.id}`, { method: 'DELETE' })
    await loadItems()
  } catch (error) {
    errorMessage.value = error.message
  }
}

onMounted(loadItems)
</script>

<template>
  <div class="page">
    <header class="page__header">
      <div>
        <p class="page__eyebrow">Gin + Vue3 Demo</p>
        <h1>Items 管理台</h1>
        <p class="page__subtitle">基于 Element Plus 的 CRUD 示例</p>
      </div>
      <el-button type="primary" plain :loading="loading" @click="loadItems">
        刷新数据
      </el-button>
    </header>

    <el-row :gutter="24">
      <el-col :xs="24" :lg="9">
        <el-card shadow="hover" class="panel">
          <template #header>
            <div class="panel__header">
              <span>{{ formTitle }}</span>
              <el-tag v-if="isEditing" type="warning" effect="light">编辑中</el-tag>
            </div>
          </template>

          <el-form label-position="top" :model="form" class="form" @submit.prevent>
            <el-form-item label="名称" required>
              <el-input v-model="form.name" placeholder="请输入名称" />
            </el-form-item>
            <el-form-item label="描述">
              <el-input v-model="form.description" type="textarea" :rows="4" placeholder="请输入描述" />
            </el-form-item>
            <el-form-item label="价格">
              <el-input-number v-model="form.price" :min="0" :precision="2" :step="1" class="full-width" />
            </el-form-item>
            <el-alert
              v-if="errorMessage"
              :title="errorMessage"
              type="error"
              show-icon
              :closable="false"
            />
            <div class="form__actions">
              <el-button type="primary" :loading="loading" @click="saveItem">
                {{ isEditing ? '保存修改' : '创建' }}
              </el-button>
              <el-button v-if="isEditing" @click="resetForm">取消编辑</el-button>
            </div>
          </el-form>
        </el-card>
      </el-col>

      <el-col :xs="24" :lg="15">
        <el-card shadow="hover" class="panel">
          <template #header>
            <div class="panel__header">
              <span>Item 列表</span>
              <el-tag v-if="loading" type="info" effect="plain">加载中...</el-tag>
            </div>
          </template>

          <el-table
            :data="items"
            stripe
            style="width: 100%"
            :empty-text="loading ? '加载中...' : '暂无数据'"
          >
            <el-table-column prop="id" label="ID" width="80" />
            <el-table-column prop="name" label="名称" min-width="140" />
            <el-table-column prop="description" label="描述" min-width="200" />
            <el-table-column prop="price" label="价格" width="120">
              <template #default="scope">
                <span>¥{{ Number(scope.row.price || 0).toFixed(2) }}</span>
              </template>
            </el-table-column>
            <el-table-column label="创建时间" min-width="180">
              <template #default="scope">
                <span>{{ formatTime(scope.row.created_at) }}</span>
              </template>
            </el-table-column>
            <el-table-column label="更新时间" min-width="180">
              <template #default="scope">
                <span>{{ formatTime(scope.row.updated_at) }}</span>
              </template>
            </el-table-column>
            <el-table-column label="操作" width="200">
              <template #default="scope">
                <el-button size="small" @click="startEdit(scope.row)">编辑</el-button>
                <el-button size="small" type="danger" @click="removeItem(scope.row)">删除</el-button>
              </template>
            </el-table-column>
          </el-table>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>
