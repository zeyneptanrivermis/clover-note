/** @type {import('tailwindcss').Config} */
module.exports = {
  darkMode: ['class', '.dark-mode'],
  content: [
    "./src/**/*.{html,ts}",
  ],
  theme: {
    extend: {
      fontFamily: {
        sans: ['Satoshi', 'system-ui', '-apple-system', 'BlinkMacSystemFont', 'Segoe UI', 'Roboto', 'sans-serif'],
        heading: ['Cabinet Grotesk', 'Satoshi', 'sans-serif'],
        display: ['Cabinet Grotesk', 'Satoshi', 'sans-serif'],
      },
      colors: {
        // Pure bases
        pure: {
          white: '#ffffff',
          black: '#000000',
        },
        // Brand green (#19C37D primary)
        brand: {
          50: '#edfcf4',
          100: '#d4f7e5',
          200: '#abedd0',
          300: '#74ddb3',
          400: '#3ec492',
          500: '#19C37D',
          600: '#0ea365',
          700: '#0d8152',
          800: '#0f6643',
          900: '#0e5438',
          950: '#052f20',
          DEFAULT: '#19C37D',
        },
        // Alias clover to brand for backward-compatibility
        clover: {
          50: '#edfcf4',
          100: '#d4f7e5',
          200: '#abedd0',
          300: '#74ddb3',
          400: '#3ec492',
          500: '#19C37D',
          600: '#0ea365',
          700: '#0d8152',
          800: '#0f6643',
          900: '#0e5438',
          950: '#052f20',
          DEFAULT: '#19C37D',
        },
        // Neutral scale
        neutral: {
          50: '#fafafa',
          100: '#f4f4f5',
          200: '#e4e4e7',
          300: '#d4d4d8',
          400: '#a1a1aa',
          500: '#71717a',
          600: '#52525b',
          700: '#3f3f46',
          800: '#27272a',
          900: '#18181b',
          950: '#09090b',
        },
        // Semantic design token mappings
        surface: {
          canvas: 'var(--surface-canvas)',
          subtle: 'var(--surface-subtle)',
          muted: 'var(--surface-muted)',
          card: 'var(--surface-card)',
          overlay: 'var(--surface-overlay)',
        },
        stroke: {
          subtle: 'var(--border-subtle)',
          default: 'var(--border-default)',
          strong: 'var(--border-strong)',
        },
        content: {
          primary: 'var(--text-primary)',
          secondary: 'var(--text-secondary)',
          muted: 'var(--text-muted)',
          faint: 'var(--text-faint)',
          inverse: 'var(--text-inverse)',
        },
        // Status & feedback
        status: {
          success: '#19C37D',
          'success-bg': 'var(--status-success-bg)',
          error: '#EF4444',
          'error-bg': 'var(--status-error-bg)',
          warning: '#F59E0B',
          'warning-bg': 'var(--status-warning-bg)',
          info: '#3B82F6',
          'info-bg': 'var(--status-info-bg)',
        },
      },
      borderRadius: {
        'xs': '4px',
        'sm': '8px',
        'md': '12px',
        'lg': '16px',
        'xl': '20px',
        '2xl': '24px',
        'twelve': '12px',
      },
      boxShadow: {
        'elevation-xs': '0 1px 2px 0 rgba(0, 0, 0, 0.04)',
        'elevation-sm': '0 1px 3px 0 rgba(0, 0, 0, 0.06), 0 1px 2px -1px rgba(0, 0, 0, 0.04)',
        'elevation-md': '0 4px 6px -1px rgba(0, 0, 0, 0.07), 0 2px 4px -2px rgba(0, 0, 0, 0.04)',
        'elevation-lg': '0 10px 15px -3px rgba(0, 0, 0, 0.08), 0 4px 6px -4px rgba(0, 0, 0, 0.03)',
        'brand': '0 4px 14px 0 rgba(25, 195, 125, 0.22)',
        'brand-lg': '0 8px 24px 0 rgba(25, 195, 125, 0.32)',
      },
      transitionTimingFunction: {
        'bounce-sm': 'cubic-bezier(0.16, 1, 0.3, 1)',
      }
    }
  },
  plugins: [],
}
