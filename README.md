# Social Network

A modern monorepo social network application built with Next.js (web) and Express (API).

## 🚀 Quick Start

### Prerequisites

- Node.js 20+ (recommended to use [nvm](https://github.com/nvm-sh/nvm))
- pnpm 9.0.0+

### Installation

```bash
# Install dependencies
pnpm install
```

### Environment Setup

Create `.env` files based on examples:

```bash
# API
cp apps/api/.env.example apps/api/.env

# Web
cp apps/web/.env.example apps/web/.env
```

**Note:** If `.env.example` files don't exist yet, create them manually with the following content:

**`apps/api/.env.example`:**

```env
PORT=4000
NODE_ENV=development
CORS_ORIGIN=http://localhost:3000
```

**`apps/web/.env.example`:**

```env
NEXT_PUBLIC_APP_URL=http://localhost:3000
```

### Development

```bash
# Run all applications (web + api)
pnpm dev

# Or run separately:
# Web (http://localhost:3000)
cd apps/web && pnpm dev

# API (http://localhost:4000)
cd apps/api && pnpm dev
```

## 📦 Project Structure

```
social-network/
├── apps/
│   ├── api/          # Express API server with WebSocket support
│   └── web/          # Next.js web application
├── packages/
│   └── shared/       # Shared code between applications
├── turbo.json        # Turborepo configuration
├── tsconfig.base.json # Base TypeScript configuration
└── package.json      # Root package.json with workspace scripts
```

## 🛠️ Available Scripts

### Root Commands (runs for all applications)

- `pnpm dev` - Start development mode
- `pnpm dev --turbo` - Start with Turbopack (faster)
- `pnpm build` - Build all applications
- `pnpm start` - Start in production mode
- `pnpm lint` - Lint code
- `pnpm format` - Format code with Prettier
- `pnpm format:check` - Check code formatting (for CI)
- `pnpm type-check` - Type check with TypeScript
- `pnpm clean` - Clean all build artifacts
- `pnpm test` - Run all tests
- `pnpm test:watch` - Run tests in watch mode
- `pnpm test:coverage` - Run tests with coverage report
- `pnpm outdated` - Check for outdated packages
- `pnpm audit` - Check for security vulnerabilities

### Application-Specific Commands

Navigate to the application directory and use the same commands:

```bash
cd apps/api
pnpm dev          # Start API with hot reload
pnpm build        # Build API
pnpm start        # Start built API
pnpm lint         # Lint code
pnpm type-check   # Type check
```

## 🏗️ Tech Stack

### Web Application

- **Framework**: Next.js 16
- **UI Library**: React 19
- **Styling**: Tailwind CSS 4
- **Language**: TypeScript 5
- **Compiler**: React Compiler

### API Server

- **Framework**: Express 4
- **WebSocket**: ws
- **Language**: TypeScript 5
- **Build Tool**: tsup
- **Runtime**: Node.js (ESM)
- **Security**: Helmet, CORS, Rate Limiting

### Monorepo Tools

- **Build System**: Turborepo
- **Package Manager**: pnpm workspaces
- **Linting**: ESLint 9
- **Formatting**: Prettier

## 📝 Development Guide

### Adding Dependencies

```bash
# Add dev dependency to root (shared tools)
pnpm add -D <package> -w

# Add dependency to specific application
cd apps/web
pnpm add <package>

# Add dependency to workspace package
cd packages/shared
pnpm add <package>
```

### Shared Code

Shared code is located in `packages/shared` and can be imported as `@sn/shared` in any application:

```typescript
import { WsEvent } from "@sn/shared";
```

### TypeScript Configuration

- Base config: `tsconfig.base.json`
- Application configs extend the base config
- Path aliases are configured for shared packages

### Code Quality

- **ESLint**: Configured with TypeScript and React rules
- **Prettier**: Consistent code formatting
- **EditorConfig**: Editor settings for consistency

### Performance Optimization

```bash
# Analyze bundle size
cd apps/web
ANALYZE=true pnpm build

# Use Turbopack for faster development
pnpm dev --turbo
```

### Dependency Management

```bash
# Check for outdated packages
pnpm outdated

# Check for security vulnerabilities
pnpm audit

# Fix security vulnerabilities
pnpm audit --fix

# Update all dependencies
pnpm update --latest
```

## 🚫 Cache Busting

The project is configured to prevent caching issues with old versions:

### Web (Next.js)

- Each build gets a unique `buildId` based on version and timestamp
- HTML pages are sent with `no-cache` headers
- Static files (JS/CSS) are automatically versioned by Next.js

### API

- Build version is embedded during compilation (version + timestamp)
- All API responses include `no-cache` headers
- Version is available in `X-Build-Version` header and `/api/health` endpoint

This ensures that after each deployment, clients receive the latest version of the application without caching issues.

## 🌐 API Endpoints

### Health Check

```
GET /api/health
```

Returns:

```json
{
  "status": "ok",
  "version": "1.0.0-1234567890"
}
```

### WebSocket

The API server includes WebSocket support on the same port. Connect to `ws://localhost:4000` for real-time communication.

**WebSocket Features:**

- Origin validation for security
- Message size limits (1MB max)
- JSON message validation
- Error handling and logging

## 🔧 Configuration Files

- **TypeScript**: `tsconfig.base.json` (base configuration)
- **ESLint**: `eslint.config.mjs` (root) + app-specific configs
- **Prettier**: `.prettierrc.json`
- **EditorConfig**: `.editorconfig`
- **Turborepo**: `turbo.json`
- **Node Version**: `.nvmrc`
- **Commitlint**: `commitlint.config.js` (commit message validation)
- **Husky**: `.husky/` (git hooks)

## 📝 Commit Convention

This project uses [Conventional Commits](https://www.conventionalcommits.org/).

### Format

```
<type>(<scope>): <subject>
```

### Types

- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc)
- `refactor`: Code refactoring
- `perf`: Performance improvements
- `test`: Test changes
- `build`: Build system changes
- `ci`: CI configuration changes
- `chore`: Other changes

### Pre-commit Hooks

Before each commit, the following checks run automatically:

- ✅ Linting (ESLint)
- ✅ Code formatting (Prettier)
- ✅ Type checking (TypeScript)
- ✅ Commit message validation (Commitlint)

See `.husky/COMMIT_CONVENTION.md` for detailed rules.

## 🔒 Security

### Backend (API) Security

The API server includes comprehensive security measures:

- **Helmet**: Sets various HTTP headers for security
- **CORS**: Configurable CORS with origin whitelist
- **Rate Limiting**: 100 requests per 15 minutes (production), 1000 (development)
- **JSON Payload Limits**: 10MB max with strict parsing
- **WebSocket Origin Verification**: Validates WebSocket connections by origin

#### Environment Variables

Create `apps/api/.env` with:

```env
# Server
PORT=4000
NODE_ENV=development

# CORS (comma-separated list of allowed origins)
CORS_ORIGIN=http://localhost:3000,https://yourdomain.com
```

### Frontend (Web) Security

The Next.js application includes:

- **Security Headers**: X-Content-Type-Options, X-Frame-Options, X-XSS-Protection
- **CSP**: Content Security Policy for XSS protection
- **HSTS**: Strict Transport Security for HTTPS enforcement
- **Permissions Policy**: Restricts browser features (camera, microphone, etc.)
- **Image Security**: SVG disabled, CSP for images

All security headers are automatically applied in production mode.

## 🐛 Troubleshooting

### Common Issues

**Port already in use:**

```bash
# Kill process on port 3000
lsof -ti:3000 | xargs kill -9

# Kill process on port 4000
lsof -ti:4000 | xargs kill -9
```

**Module not found errors:**

```bash
# Clear node_modules and reinstall
pnpm clean
rm -rf node_modules apps/*/node_modules packages/*/node_modules
pnpm install
```

**TypeScript errors:**

```bash
# Clear TypeScript cache
find . -name "*.tsbuildinfo" -delete
pnpm type-check
```

**Build cache issues:**

```bash
# Clear Turborepo cache
pnpm clean
rm -rf .turbo
pnpm build
```

**Husky hooks not working:**

```bash
# Reinstall husky hooks
pnpm exec husky install
chmod +x .husky/*
```

## 📚 Additional Resources

- [Next.js Documentation](https://nextjs.org/docs)
- [Express Documentation](https://expressjs.com/)
- [Turborepo Documentation](https://turbo.build/repo/docs)
- [pnpm Documentation](https://pnpm.io/)
- [TypeScript Documentation](https://www.typescriptlang.org/docs/)

## 📊 Project Assessment

See [PROJECT_ASSESSMENT.md](./PROJECT_ASSESSMENT.md) for a comprehensive evaluation of the project setup, current status, and recommendations for improvements before starting development.

**Current Status:** ⭐ 9.5/10 - Excellent foundation, fully ready for development!

See [PROJECT_REASSESSMENT.md](./PROJECT_REASSESSMENT.md) for the latest comprehensive evaluation.

## 🧪 Testing

See [TESTING.md](./TESTING.md) for comprehensive testing guide with examples:

- Backend API testing (Supertest)
- Frontend component testing (React Testing Library)
- Shared utilities testing
- Testing patterns and best practices
- Ready-to-use test examples

**Quick start:**

```bash
# Run all tests
pnpm test

# Run tests in watch mode
pnpm test:watch

# Run tests with coverage
pnpm test:coverage
```

## 🚀 Improvements & Optimization

See [IMPROVEMENTS.md](./IMPROVEMENTS.md) for detailed guides on:

- Bundle analysis and optimization
- Performance improvements (Turbopack)
- Testing setup (Vitest, Playwright)
- CI/CD configuration (GitHub Actions)
- Docker containerization
- Monitoring and analytics
- Database setup
- Authentication setup
- And much more with ready-to-use commands

## 📄 License

ISC
