/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      colors: {
        brand: {
          navy: '#0c2340',
          green: '#2d6a4f',
          light: '#52b788',
        },
      },
    },
  },
  plugins: [],
}
