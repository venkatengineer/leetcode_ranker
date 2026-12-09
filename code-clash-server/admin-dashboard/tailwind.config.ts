import type { Config } from "tailwindcss";

const config: Config = {
  content: [
    "./app/**/*.{js,ts,jsx,tsx,mdx}",
    "./components/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  theme: {
    extend: {
      colors: {
        obsidian: "#111318",
        surface: "#181B22",
        card: "#1E222B",
        offwhite: "#F4F0E8",
        vermilion: "#E94343",
        gold: "#F5C84C",
        clashblue: "#7188F5",
      },
    },
  },
  plugins: [],
};

export default config;
