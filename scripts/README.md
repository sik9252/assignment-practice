# Scripts

## new-react-assignment.sh

Create a new assignment folder with Vite React + TypeScript.

### Usage

```bash
./scripts/new-react-assignment.sh <assignment-folder> [source-challenge-folder]
```

### Examples

```bash
# Create a blank React+TS assignment
./scripts/new-react-assignment.sh nft-preview-card

# Create React+TS assignment and copy Frontend Mentor files from source folder
./scripts/new-react-assignment.sh mortgage-repayment-calculator mortgage-repayment-calculator-main
```

### What It Does

1. Creates a Vite React + TypeScript project.
2. Installs npm dependencies.
3. Optionally copies challenge files from source folder:
   - `assets/`
   - `design/`
   - `preview.jpg`
   - `style-guide.md`
   - `README-template.md`
   - `README.md`
4. If `source-challenge-folder/index.html` exists, converts its `<body>` markup into JSX and writes it directly into `src/App.tsx` (instead of the Vite counter template).
5. Does not generate starter CSS files (`src/App.css`, `src/index.css`) and removes class/className attributes from converted markup.
