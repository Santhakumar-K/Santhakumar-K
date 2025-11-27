/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    "./app/**/*.{js,ts,jsx,tsx}",
    "./components/**/*.{js,ts,jsx,tsx}",
    "./lib/**/*.{js,ts,jsx,tsx}"
  ],
  theme: {
    extend: {
      colors: {
        brand: {
          teal: "#0891B2",
          navy: "#1E3A8A",
          green: "#10B981",
          amber: "#F59E0B",
          red: "#DC2626",
          background: "#F8FAFC"
        }
      },
      boxShadow: {
        card: "0 10px 35px rgba(15, 23, 42, 0.08)"
      }
    }
  },
  plugins: []
};
