import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  base: '/logistics/',
  plugins: [react()],
  server: {
    proxy: {
      '/logistics/api': { target: 'http://localhost:3000', rewrite: (p) => p.replace(/^\/logistics/, '') },
    },
  },
});
