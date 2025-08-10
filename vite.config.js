import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// THAY 'your-repo' bằng đúng tên repo GitHub
export default defineConfig({
  base: '/yeuebe/',
  plugins: [react()],
})