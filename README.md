# 🛠️ Flutter Project Scripts

Collection of useful scripts for Flutter development, building, and deployment.

## 📋 Available Scripts

### 🚀 Development

#### `setup.sh`
First-time project setup. Installs dependencies and configures the environment.
```bash
./setup.sh
```

#### `run-dev.sh`
Run the app in development mode with various options.
```bash
./run-dev.sh                    # Run on default device
./run-dev.sh -d chrome          # Run on Chrome
./run-dev.sh --profile          # Run in profile mode
./run-dev.sh -d android --release
```

### 📦 Building

#### `build.sh`
Build APK, AAB, or IPA with various options.
```bash
./build.sh                      # Build release APK
./build.sh --both               # Build APK and AAB
./build.sh --aab --profile      # Build profile AAB
./build.sh --all                # Build everything
./build.sh --skip-clean         # Skip flutter clean
```

### 🧹 Maintenance

#### `clean.sh`
Deep clean the project (removes all build artifacts).
```bash
./clean.sh
```

#### `format.sh`
Format all Dart code in the project.
```bash
./format.sh
```

### 🔍 Quality Assurance

#### `analyze.sh`
Run static code analysis and check code quality.
```bash
./analyze.sh
```

#### `test.sh`
Run tests with various options.
```bash
./test.sh                       # Run all tests
./test.sh --unit                # Run unit tests only
./test.sh --coverage            # Generate coverage report
./test.sh --watch               # Run in watch mode
```

### 🔧 Code Generation

#### `generate.sh`
Run build_runner for code generation.
```bash
./generate.sh                   # Generate once
./generate.sh --watch           # Watch mode
./generate.sh --no-delete       # Don't delete conflicting outputs
```

### 🔢 Version Management

#### `version-bump.sh`
Bump version number in pubspec.yaml.
```bash
./version-bump.sh patch         # 1.0.0 -> 1.0.1
./version-bump.sh minor         # 1.0.0 -> 1.1.0
./version-bump.sh major         # 1.0.0 -> 2.0.0
./version-bump.sh build         # 1.0.0+1 -> 1.0.0+2
```

### 🎨 Assets

#### `icons.sh`
Generate app icons from source image.
```bash
./icons.sh
```

#### `splash.sh`
Generate splash screens from source image.
```bash
./splash.sh
```

### 🚀 Deployment

#### `deploy.sh`
Build and prepare app for deployment.
```bash
./deploy.sh production          # Deploy to production
./deploy.sh staging             # Deploy to staging
./deploy.sh dev                 # Deploy to development
```

## 🔄 Typical Workflows

### First Time Setup
```bash
./setup.sh
./run-dev.sh
```

### Daily Development
```bash
./format.sh
./analyze.sh
./test.sh
./run-dev.sh
```

### Before Committing
```bash
./format.sh
./analyze.sh
./test.sh
```

### Release Build
```bash
./version-bump.sh patch
./test.sh --coverage
./analyze.sh
./build.sh --both
```

### Clean Build
```bash
./clean.sh
./build.sh --both
```

## 📝 Notes

- All scripts should be run from the project root directory
- Scripts are designed for macOS/Linux (use Git Bash on Windows)
- Make sure scripts are executable: `chmod +x *.sh`
- Check script help: `./<script-name>.sh --help`

## 🔧 Customization

Feel free to modify these scripts to match your project needs:
- Add custom build flavors
- Integrate with CI/CD pipelines
- Add deployment to app stores
- Include custom pre/post build steps

## 🐛 Troubleshooting

### Permission Denied
```bash
chmod +x *.sh
```

### Script Not Found
Make sure you're in the project root directory.

### Flutter Not Found
Ensure Flutter is installed and in your PATH.
