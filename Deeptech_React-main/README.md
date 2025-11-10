# Drug Reporting Admin Dashboard

A modern, professional web admin dashboard for managing anonymous drug reports submitted by users. Built with React, TypeScript, and Tailwind CSS.

## Features

### Main Features
- **Reports Management**: View, filter, and manage anonymous reports with images, locations, and descriptions
- **Vehicle Tracking**: Monitor and track vehicles of interest
- **News Management**: Create and manage news articles
- **Analytics Dashboard**: View insights and statistics about reports
- **Settings**: Configure notifications, security, and general preferences

### Key Capabilities
- Responsive design that works on all devices
- Professional UI/UX with modern design patterns
- Real-time filtering and search
- Report detail views with map integration
- Status and priority management
- Category-based organization

## Getting Started

### Prerequisites
- Node.js 18+ and npm/yarn

### Installation

1. Install dependencies:
```bash
npm install
```

2. Start the development server:
```bash
npm run dev
```

3. Open your browser and navigate to `http://localhost:3000`

### Build for Production

```bash
npm run build
```

The built files will be in the `dist` directory.

## Project Structure

```
src/
├── components/       # Reusable components
│   └── layout/      # Layout components (sidebar, header)
├── pages/           # Page components
│   ├── ReportsPage.tsx
│   ├── ReportDetailPage.tsx
│   ├── VehicleTrackingPage.tsx
│   ├── NewsPage.tsx
│   ├── AnalyticsPage.tsx
│   └── SettingsPage.tsx
├── types/           # TypeScript type definitions
├── data/            # Mock data
├── App.tsx          # Main app component with routing
└── main.tsx         # Entry point
```

## Technologies Used

- **React 18**: UI library
- **TypeScript**: Type safety
- **React Router**: Navigation
- **Tailwind CSS**: Styling
- **Vite**: Build tool
- **Lucide React**: Icons
- **date-fns**: Date formatting

## Features in Detail

### Reports Page
- View all anonymous reports
- Filter by status, priority, and category
- Search by description, location, or category
- Sort by date or priority
- View detailed report information with images and maps

### Vehicle Tracking
- Track vehicles of interest
- View last seen location and time
- Add notes and status updates
- Quick access to map locations

### News Management
- Create, edit, and delete news articles
- Publish/unpublish articles
- Add images to articles
- Search and filter news

### Analytics
- Total reports statistics
- Reports by category and priority
- Resolution rate tracking
- Time-based reporting trends

### Settings
- Notification preferences
- Security settings (2FA, session timeout)
- General preferences (language, timezone, date format)

## Customization

The dashboard uses Tailwind CSS for styling. You can customize colors, spacing, and other design tokens in `tailwind.config.js`.

## Future Enhancements

- Backend API integration
- Real-time updates
- User authentication
- Advanced analytics charts
- Export functionality
- Bulk operations
- Map integration (Google Maps/Mapbox)

## License

This project is for internal use.

