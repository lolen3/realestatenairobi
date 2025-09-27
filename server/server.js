const express = require('express');
const path = require('path');
const app = express();

// Middleware
app.use(express.json());
app.use(express.static(path.join(__dirname, '../public'))); // Serve static files

// Sample API route (expand this later)
app.get('/api/ping', (req, res) => {
    res.json({ message: 'NairobiHomes API is alive!' });
});

// Catch-all route for SPA fallback
app.get('*', (req, res) => {
    res.sendFile(path.join(__dirname, '../public/index.html'));
});

// Server config
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
    console.log(`NairobiHomes server running at http://localhost:${PORT}`);
});
