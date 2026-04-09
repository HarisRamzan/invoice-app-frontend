# Invoice App Frontend

A modern, production-ready React 18 application built with TypeScript, Vite, and Tailwind CSS. This application provides a complete authentication system and dashboard interface for invoice management.

## 🚀 Features

- **React 18** with TypeScript for type safety
- **Vite** for fast development and optimized builds
- **Tailwind CSS** for utility-first styling
- **React Router v6** with lazy loading and protected routes
- **Redux Toolkit** for global state management
- **TanStack Query** for efficient data fetching and caching
- **React Hook Form** + **Zod** for form validation
- **Axios** with automatic token refresh
- **JWT Authentication** with secure token storage
- **Docker** support for containerized deployment
- **ESLint** + **Prettier** for code quality

## 📁 Project Structure

```
src/
├── api/
│   └── axiosClient.ts           # API client with token management
├── assets/                      # Static assets
├── components/
│   ├── common/
│   │   ├── LoadingSpinner.tsx
│   │   └── ProtectedRoute.tsx   # Route protection component
│   └── layout/                  # Layout components
├── contexts/                    # React contexts
├── hooks/
│   └── useAuth.ts              # Authentication hook
├── layouts/
│   ├── DashboardLayout.tsx
│   ├── Header.tsx
│   └── Sidebar.tsx
├── pages/
│   ├── auth/
│   │   ├── LoginPage.tsx
│   │   └── RegisterPage.tsx
│   └── dashboard/
│       ├── DashboardPage.tsx
│       ├── InvoicesPage.tsx
│       ├── ClientsPage.tsx
│       └── SettingsPage.tsx
├── providers/
│   └── ReactQueryProvider.tsx  # React Query setup
├── routes/
│   └── AppRouter.tsx           # Application routing
├── store/
│   ├── index.ts                # Redux store configuration
│   └── authSlice.ts            # Authentication state
├── utils/
│   └── validationSchemas.ts    # Zod validation schemas
├── App.tsx
├── main.tsx
└── index.css
```

## 🛠️ Installation & Setup

### Prerequisites

- Node.js 18+ and npm
- Git

### Local Development

1. **Clone the repository**
```bash
git clone <repository-url>
cd invoice-app-frontend
```

2. **Install dependencies**
```bash
npm install
```

3. **Environment setup**
```bash
cp .env.example .env
```

4. **Configure environment variables**
Edit `.env` file with your settings:
```env
VITE_API_BASE_URL=http://localhost:5000/api
VITE_APP_ENV=development
```

5. **Start development server**
```bash
npm run dev
```

The application will be available at `http://localhost:3000`

### Build for Production

```bash
npm run build
```

Built files will be in the `dist/` directory.

## 🐳 Docker Deployment

### Single Container Build

1. **Build Docker image**
```bash
docker build -t invoice-app-frontend .
```

2. **Run container**
```bash
docker run -p 3000:80 invoice-app-frontend
```

### Docker Compose (Recommended)

1. **Start all services**
```bash
docker-compose up -d
```

2. **Stop services**
```bash
docker-compose down
```

3. **View logs**
```bash
docker-compose logs -f frontend
```

### Environment Variables for Docker

Create a `.env` file in the root directory:
```env
VITE_API_BASE_URL=http://localhost:5000/api
VITE_APP_ENV=production
DATABASE_URL=postgresql://user:password@database:5432/invoiceapp
JWT_SECRET=your-super-secret-jwt-key
```

## 🔐 Authentication Flow

The application implements a secure JWT-based authentication system:

1. **Token Storage**: Prefers httpOnly cookies, falls back to localStorage
2. **Auto Refresh**: Automatically refreshes expired tokens
3. **Protected Routes**: Guards dashboard routes from unauthenticated access
4. **Persistent Sessions**: Maintains login state across browser sessions

### API Integration

The app expects the following backend endpoints:

- `POST /api/auth/login` - User login
- `POST /api/auth/register` - User registration
- `POST /api/auth/refresh` - Token refresh
- `POST /api/auth/logout` - User logout
- `GET /api/auth/me` - Get current user

## 🎨 UI Components

### Custom CSS Classes

The application includes utility classes in `src/index.css`:

- `.btn-primary` - Primary button styling
- `.btn-secondary` - Secondary button styling
- `.input-field` - Form input styling
- `.card` - Card container styling

### Theme Colors

The Tailwind configuration includes a custom primary color palette:
- `primary-50` to `primary-700` for consistent branding

## 📱 Responsive Design

The application is fully responsive and works on:
- Desktop (1024px+)
- Tablet (768px - 1023px)
- Mobile (320px - 767px)

## 🔧 Development Scripts

```bash
# Start development server
npm run dev

# Build for production
npm run build

# Preview production build
npm run preview

# Lint code
npm run lint

# Format code
npm run format

# Type check
npm run type-check
```

## 🚀 Deployment Options

### 1. Static Hosting (Netlify, Vercel)
- Build the app with `npm run build`
- Deploy the `dist/` folder
- Configure redirects for SPA routing

### 2. Docker Container
- Use the provided Dockerfile
- Deploy to any container platform (AWS ECS, Google Cloud Run, etc.)

### 3. Traditional Web Server
- Build the app and serve the `dist/` folder with Nginx or Apache
- Configure proper routing for SPA

## 🔍 Testing

The application is set up for testing with:
- Jest for unit tests
- React Testing Library for component tests
- Cypress for E2E tests (can be added)

## 📝 Code Quality

- **ESLint**: Enforces code quality and consistency
- **Prettier**: Automatic code formatting
- **TypeScript**: Static type checking
- **Husky**: Git hooks for pre-commit checks (can be added)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Troubleshooting

### Common Issues

**1. Module not found errors**
```bash
rm -rf node_modules package-lock.json
npm install
```

**2. TypeScript errors**
```bash
npm run type-check
```

**3. Build fails**
- Check environment variables
- Ensure all dependencies are installed
- Clear cache: `npm run build -- --force`

**4. Docker build issues**
- Ensure Docker is running
- Check .dockerignore doesn't exclude necessary files
- Verify base image availability

### Performance Optimization

- Enable code splitting with lazy loading (already implemented)
- Use React Query for efficient data fetching
- Implement service workers for caching (can be added)
- Optimize bundle size with tree shaking

## 📞 Support

For support and questions:
- Create an issue in the repository
- Check existing documentation
- Review the troubleshooting section

---

**Built with ❤️ using React, TypeScript, and modern web technologies.**