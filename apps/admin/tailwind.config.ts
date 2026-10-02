import type { Config } from "tailwindcss";

const config: Config = {
  content: [
    "./src/pages/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/components/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/app/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  darkMode: "class",
  theme: {
    extend: {
      colors: {
        matcha: {
          DEFAULT: "#8EB665",
          primary: "#8EB665",
          deep: "#5B8A3C",
          lime: "#A8CF80",
          soft: "#E8F2D8",
          accent: "#C2E89D",
        },
        obsidian: {
          DEFAULT: "#131715",
          base: "#131715",
          darker: "#0C0E0D",
        },
        surface: {
          DEFAULT: "#1B231D",
          charcoal: "#1B231D",
          card: "#222B25",
          cardLight: "#2D3830",
          border: "#2E3B32",
        },
        accent: {
          amber: "#FF9500",
          iris: "#5856D6",
          coral: "#FF6B6B",
          cyan: "#32ADE6",
          mint: "#34C759",
          danger: "#FF453A",
        },
      },
      fontFamily: {
        bubble: ["Fredoka", "var(--font-fredoka)", "sans-serif"],
        lexend: ["Lexend", "var(--font-lexend)", "sans-serif"],
      },
      borderRadius: {
        "3xl": "1.75rem",
        "4xl": "2.25rem",
      },
    },
  },
  plugins: [],
};

export default config;
